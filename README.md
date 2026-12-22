# pagopar-rails

Cobrá con **Pagopar** desde Ruby on Rails: crear pedidos, llevar al cliente al checkout, recibir la notificación, consultar, reversar y cobrar con tarjetas guardadas.

- Cliente en Ruby puro (`Net::HTTP`). Se puede usar fuera de Rails.
- Engine opcional que recibe las notificaciones, valida el token y llama a tu código.
- Generador de instalación.
- Tests con Ruby 3.2 a 3.4 y Rails 7.1 a 8.1.

> Proyecto independiente y de código abierto. No es un producto oficial de Pagopar ni tiene su respaldo. Pagopar es una marca de su titular.

## Un proyecto AI-first

La documentación está escrita para que la siga una persona o un agente de código:

- [AGENTS.md](AGENTS.md) tiene las reglas de integración y lo que tiene que decidir una persona.
- [docs/](docs/) es la única fuente. De ahí salen la web, `llms.txt` y `llms-full.txt`, y viaja dentro de la gema.
- Los ejemplos se revisan en CI: sintaxis, métodos del cliente y enlaces.
- Lo que no se verificó está marcado como tal.

Si trabajás con un agente, empezá por [este pedido para copiar](docs/agentes.md).

## Instalación

```ruby
gem "pagopar-rails", github: "macsimacsi/pagopar-rails"
```

```sh
bundle install
bin/rails generate pagopar:install
```

## Cómo se ve

```ruby
# Al apretar "Pagar"
response = Pagopar.client.create_order(
  id_pedido_comercio: payment.id,
  monto_total: payment.amount,
  fecha_maxima_pago: 2.days.from_now.in_time_zone("America/Asuncion"),
  comprador: { nombre: "Ana", email: "ana@example.com", documento: "1234567", telefono: "0981000000" },
  items: [{ id_producto: 1, nombre: "Remera", cantidad: 1, precio_total: payment.amount }]
)
payment.update!(pagopar_hash: response.hash_pedido)
redirect_to Pagopar.checkout_url(response.hash_pedido), allow_other_host: true
```

```ruby
# config/initializers/pagopar.rb
Pagopar.configure do |config|
  config.on_notification = ->(notification) do
    payment = Payment.find_by(pagopar_hash: notification.hash_pedido)
    PaymentSyncJob.perform_later(payment) if payment # el job consulta y decide
  end
end
```

El recorrido completo, con modelo, rutas, vistas y JavaScript, está en [Primer pago](docs/inicio-rapido.md).

## Documentación

| Página | Contenido |
|---|---|
| [Primer pago](docs/inicio-rapido.md) | De cero a un pago de prueba, archivo por archivo |
| [Notificaciones y consulta](docs/notificaciones.md) | Qué valida la gema cuando avisa Pagopar y por qué conviene consultar antes de entregar |
| [Tarjetas guardadas](docs/tarjetas.md) | Catastro, cobro recurrente y preautorización con las tarjetas de tus clientes |
| [Tips de implementación](docs/tips.md) | Errores que conviene resolver antes de cobrar |
| [Pruebas](docs/pruebas.md) | Tests listos para copiar |
| [Pasar a producción](docs/produccion.md) | Lista de control |
| [Errores frecuentes](docs/errores.md) | Del síntoma a la causa |
| [Referencia](docs/referencia.md) | Métodos, parámetros y configuración |

## Estado

- **Sin probar contra Pagopar.** Los tests usan respuestas simuladas; falta el recorrido con un comercio real.
- **Sin publicar en RubyGems.** Se instala desde GitHub.

## Sumate

Lo que más ayuda hoy es probar la gema en un entorno de pruebas real y [contar qué pasó](https://github.com/macsimacsi/pagopar-rails/issues/new/choose). No hace falta escribir código. En [CONTRIBUTING.md](CONTRIBUTING.md) está la lista de lo que falta y cómo agregarte acá:

<a href="https://github.com/macsimacsi"><img src="https://github.com/macsimacsi.png?size=96" width="48" height="48" alt="macsimacsi"></a>

## Desarrollo

```sh
bundle install
bundle exec rake test
bundle exec rubocop
bundle exec ruby site/build.rb # genera la web en _site/
```
