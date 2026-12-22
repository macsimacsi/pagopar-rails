---
title: Primer pago con Pagopar
description: De cero a un pedido pagado en una app Rails, archivo por archivo.
---
Al terminar esta guía tu tienda crea un pedido en Pagopar, lleva al cliente al checkout y consulta el resultado cuando llega la notificación.

**Necesitás:** Ruby 3.1 o superior, una app Rails 7.1 o superior con un modelo `Order` que tenga `total` en guaraníes y los datos del comprador, y las claves pública y privada del panel de Pagopar, en "Integrar con mi sitio web".

## 1. Instalar

La gema todavía no está en RubyGems, así que se instala desde GitHub:

```ruby
gem "pagopar-rails", github: "macsimacsi/pagopar-rails"
```

```sh
bundle install
bin/rails generate pagopar:install
```

El generador crea `config/initializers/pagopar.rb` y monta el engine en `/pagopar`. Guardá las claves en las credenciales de Rails, nunca en el repositorio en texto plano:

```yaml
# bin/rails credentials:edit
pagopar:
  public_key: "..."
  private_key: "..."
```

## 2. Un registro por intento de pago

`id_pedido_comercio` no se puede repetir, tampoco entre desarrollo y producción. Con una tabla `payments`, cada intento tiene su número y el pedido puede reintentarse:

```ruby
# db/migrate/20260101000001_create_payments.rb
class CreatePayments < ActiveRecord::Migration[7.1]
  def change
    create_table :payments do |t|
      t.references :order, null: false, foreign_key: true
      t.integer :amount, null: false
      t.string :status, null: false, default: "pending"
      t.string :pagopar_hash, index: { unique: true }
      t.string :receipt_number
      t.datetime :expires_at
      t.timestamps
    end
  end
end
```

```ruby
# app/models/payment.rb
class Payment < ApplicationRecord
  belongs_to :order

  enum :status, %w[pending paid cancelled review expired].index_by(&:itself)

  # Crea el pedido en Pagopar y guarda el hash que lo identifica.
  def start_checkout!
    self.expires_at = 2.days.from_now
    response = Pagopar.client.create_order(
      id_pedido_comercio: id,
      monto_total: amount,
      fecha_maxima_pago: expires_at.in_time_zone("America/Asuncion"),
      descripcion_resumen: "Pedido #{order_id}",
      comprador: { nombre: order.buyer_name, email: order.buyer_email,
                   documento: order.buyer_document, telefono: order.buyer_phone },
      items: [{ id_producto: order_id, nombre: "Pedido #{order_id}", cantidad: 1, precio_total: amount }]
    )
    update!(pagopar_hash: response.hash_pedido)
  end

  # Pregunta a Pagopar cómo está el pedido. Se puede llamar las veces que haga falta.
  def sync!
    resultado = Pagopar.client.order(pagopar_hash).resultado
    pedido = Pagopar::Notification.new({ "resultado" => resultado })

    with_lock do
      next if paid? || review?

      if pedido.cancelled?
        update!(status: "cancelled")
      elsif pedido.paid?
        matches = BigDecimal(pedido.monto.to_s) == amount
        update!(status: matches ? "paid" : "review", receipt_number: pedido.numero_comprobante_interno)
      end
    end
  end
end
```

Agregá `has_many :payments` en `Order` y cambiá `buyer_name` y los demás por los nombres de tus columnas.

## 3. Controlador y rutas

```ruby
# app/controllers/payments_controller.rb
class PaymentsController < ApplicationController
  # Buscá siempre dentro de los pedidos de quien compra (por ejemplo, current_user.orders).
  def create
    order = Order.find(params[:order_id])
    payment = order.payments.create!(amount: order.total)
    payment.start_checkout!
    redirect_to Pagopar.checkout_url(payment.pagopar_hash), allow_other_host: true
  rescue Pagopar::ApiError, Pagopar::ConnectionError => e
    Rails.error.report(e, handled: true)
    redirect_to order_url(order), alert: "No pudimos iniciar el pago. Probá de nuevo."
  end

  # Pagopar trae al comprador de vuelta acá, con el hash del pedido.
  def show
    payment = Payment.find_by!(pagopar_hash: params[:pagopar_hash])
    PaymentSyncJob.perform_later(payment)
    redirect_to order_url(payment.order), notice: "Estamos confirmando tu pago."
  end
end
```

```ruby
# config/routes.rb
Rails.application.routes.draw do
  mount Pagopar::Engine => "/pagopar"

  resources :orders, only: :show do
    resources :payments, only: :create
  end
  get "pagos/resultado/:pagopar_hash", to: "payments#show", as: :payment_result
end
```

El botón va en la página del pedido. Como la respuesta redirige a otro sitio, hay que apagar Turbo en ese formulario:

```erb
<%= button_to "Pagar con Pagopar", order_payments_path(@order), form: { data: { turbo: false } } %>
```

## 4. Recibir la notificación

```ruby
# app/jobs/payment_sync_job.rb
class PaymentSyncJob < ApplicationJob
  retry_on Pagopar::ConnectionError, wait: :polynomially_longer, attempts: 5

  def perform(payment)
    payment.sync!
  end
end
```

```ruby
# config/initializers/pagopar.rb
Pagopar.configure do |config|
  pagopar = Rails.application.credentials.pagopar || {}

  config.public_key  = pagopar[:public_key]
  config.private_key = pagopar[:private_key]
  config.logger      = Rails.logger

  config.on_notification = ->(notification) do
    payment = Payment.find_by(pagopar_hash: notification.hash_pedido)
    PaymentSyncJob.perform_later(payment) if payment
  end
end
```

La notificación dispara una consulta en vez de marcar el pago directamente. [Notificaciones](notificaciones.md) explica por qué.

## 5. Cargar las URLs en el panel

En "Integrar con mi sitio web" completá:

- **URL de respuesta:** `https://tu-dominio.com.py/pagopar/notifications`
- **URL de redirección:** `https://tu-dominio.com.py/pagos/resultado/` seguida de la variable del hash que indica el panel.

Pagopar tiene que poder llegar a la primera, así que en desarrollo necesitás un túnel HTTPS hacia tu máquina.

## Qué sigue

- [Notificaciones y consulta](notificaciones.md): qué está firmado y qué no.
- [Tips de implementación](tips.md): los errores más comunes y cómo evitarlos.
- [Pasar a producción](produccion.md): los tres pasos que pide Pagopar.
