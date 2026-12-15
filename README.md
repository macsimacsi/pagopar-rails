# pagopar-rails

Integración de [Pagopar](https://www.pagopar.com) para Ruby on Rails: crear pedidos, redirigir al checkout,
recibir la notificación de pago, consultar, reversar y pagos recurrentes con tarjetas catastradas.

- Cliente en Ruby puro (`Net::HTTP`), usable fuera de Rails.
- Rails engine opcional que recibe las notificaciones, valida el token y te avisa.
- Probado con Ruby 3.2 a 3.4 y Rails 7.1 a 8.1.

## Instalación

```ruby
# Gemfile
gem "pagopar-rails", github: "macsimacsi/pagopar-rails"
```

```sh
bin/rails generate pagopar:install
```

```yaml
# bin/rails credentials:edit
pagopar:
  public_key: "..."
  private_key: "..."
```

Pagopar no tiene un host de pruebas aparte. El modo desarrollo/producción se cambia en el panel
del comercio ("Integrar con mi sitio web"), donde también se cargan la **URL de respuesta**
(`https://tu-dominio.com.py/pagopar/notifications`) y la **URL de redirección** al terminar el pago.

## Flujo de pago

1. **Crear el pedido** y redirigir:

   ```ruby
   response = Pagopar.client.create_order(
     id_pedido_comercio: order.id,          # único, también entre desarrollo y producción
     monto_total: order.total,              # guaraníes
     fecha_maxima_pago: 2.days.from_now,
     descripcion_resumen: "Pedido #{order.id}",
     comprador: {
       nombre: user.name, email: user.email, documento: user.ci, telefono: user.phone,
       # opcionales: ruc, razon_social, ciudad, direccion, tipo_documento ("CI" por defecto)
     },
     items: order.items.map do |item|
       { id_producto: item.id, nombre: item.name, cantidad: item.quantity, precio_total: item.total }
       # opcionales: descripcion, url_imagen, categoria ("909"), ciudad ("1"), vendedor_*
     end
   )
   order.update!(pagopar_hash: response.hash_pedido)
   redirect_to Pagopar.checkout_url(response.hash_pedido), allow_other_host: true
   ```

   `Pagopar.checkout_url(hash, forma_pago: 9)` preselecciona una forma de pago (solo para comercios
   habilitados). `Pagopar.client.payment_methods` lista las disponibles.

2. **Recibir la notificación.** El engine valida `token == sha1(private_key + hash_pedido)`, publica
   el evento y responde 200 con el mismo `resultado`, como pide Pagopar:

   ```ruby
   # config/initializers/pagopar.rb
   config.on_notification = ->(notification) do
     order = Order.find_by!(pagopar_hash: notification.hash_pedido)
     order.paid!(notification.numero_comprobante_interno) if notification.paid?
   end
   ```

   O con `ActiveSupport::Notifications.subscribe("notification.pagopar")`. Pagopar puede reenviar la
   misma notificación (y reintenta cada 10 minutos si no recibe 200), así que el callback tiene que
   ser idempotente.

3. **Página de resultado.** Pagopar redirige al comprador con el hash. Consultá el estado:

   ```ruby
   pedido = Pagopar.client.order(params[:hash]).resultado.first
   pedido["pagado"] # true / false
   ```

## Otras operaciones

```ruby
Pagopar.client.reverse_order(order.pagopar_hash)

# Pagos recurrentes / catastro de tarjetas
recurrent = Pagopar.recurrent
recurrent.add_customer(identificador: user.id, nombre_apellido: user.name, email: user.email, celular: user.phone)
recurrent.add_card(identificador: user.id, url: cards_url, proveedor: "Bancard")
recurrent.cards(identificador: user.id)
recurrent.pay(identificador: user.id, tarjeta: alias_tarjeta, hash_pedido: hash)  # pedido creado con create_order
recurrent.delete_card(identificador: user.id, tarjeta: alias_tarjeta)
```

Errores: `Pagopar::ApiError` cuando Pagopar responde `"respuesta": false` (el mensaje es el `resultado`,
por ejemplo `"Token no coincide"`), `Pagopar::ConnectionError` para timeouts o fallas de red y
`Pagopar::ConfigurationError` si falta una clave.

## Detalles a tener en cuenta

- El token de `iniciar-transaccion` usa el monto como lo imprime PHP (`strval(floatval(...))`):
  `150000.0` se firma como `"150000"`. La gema lo normaliza sola.
- La documentación de Pagopar usa `resultado` en la notificación, pero un ejemplo usa `result`.
  La gema acepta los dos.

## Desarrollo

```sh
bundle install
bundle exec rake test
bundle exec rubocop
```
