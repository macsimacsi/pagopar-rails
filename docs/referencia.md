---
title: Referencia
description: Todos los métodos públicos, sus parámetros y la configuración.
---
Los métodos de cliente devuelven un `Pagopar::Response` o lanzan `Pagopar::ApiError`. Los parámetros marcados con `?` son opcionales.

## Pedidos: `Pagopar.client`

| Método | Parámetros | Para qué |
|---|---|---|
| `create_order` | `id_pedido_comercio`, `monto_total`, `comprador`, `items`, `fecha_maxima_pago`, `descripcion_resumen?`, `tipo_pedido?`, `forma_pago?` | Crear un pedido |
| `order` | `hash_pedido` (posicional) | Consultar un pedido |
| `payment_methods` | | Listar las formas de pago |
| `reverse_order` | `hash_pedido` (posicional) | Reversar un pedido pagado |

### `comprador`

Obligatorios: `nombre`, `email`, `documento`, `telefono`. Opcionales: `ruc`, `razon_social` (por defecto, el nombre), `ciudad` (`"1"`), `direccion`, `direccion_referencia`, `coordenadas`, `tipo_documento` (`"CI"`).

### `items`

Obligatorios: `id_producto`, `nombre`, `cantidad`, `precio_total`. Opcionales: `descripcion`, `url_imagen`, `categoria` (`"909"`), `ciudad` (`"1"`) y los campos `vendedor_*`.

## Checkout

```ruby
Pagopar.checkout_url(hash)                # el cliente elige cómo pagar
Pagopar.checkout_url(hash, forma_pago: 9) # forma preseleccionada, solo comercios habilitados
```

## Tarjetas: `Pagopar.recurrent`

| Método | Parámetros |
|---|---|
| `add_customer` | `identificador`, `nombre_apellido`, `email`, `celular` |
| `add_card` | `identificador`, `url`, `proveedor?` (`"Bancard"` o `"uPay"`) |
| `confirm_card` | `identificador`, `url` |
| `cards` | `identificador` |
| `pay` | `identificador`, `tarjeta`, `hash_pedido` |
| `delete_card` | `identificador`, `tarjeta` |
| `preauthorize` | `identificador`, `tarjeta`, `monto`, `descripcion`, `id_transaccion` |
| `confirm_preauthorization` | `identificador`, `hash_pedido`, `transaccion`, `id_transaccion` |
| `cancel_preauthorization` | `identificador`, `transaccion`, `id_transaccion` |

## Respuesta

`resultado` devuelve el contenido y `hash_pedido` el hash que crea `create_order`. También están `body`, `http_status`, `error_message` y `to_h`.

## Configuración

| Opción | Por defecto | Detalle |
|---|---|---|
| `public_key`, `private_key` | | Claves del panel |
| `on_notification` | `nil` | Se llama con cada notificación de token válido |
| `logger` | `nil` | Registra método, URL y código HTTP |
| `open_timeout`, `read_timeout` | `10`, `30` | En segundos |
| `base_url` | `https://api.pagopar.com` | Para usar otro servidor |

## Más de un comercio

```ruby
client = Pagopar::Client.new(public_key: store.public_key, private_key: store.private_key)
client.order("hash-del-pedido")
```

El engine valida las notificaciones con la clave global. Si cada comercio tiene la suya, recibilas en un controlador propio con `Pagopar::Notification.new(payload, private_key: store.private_key)`.

## Sin Rails

```ruby
require "pagopar"

Pagopar.configure do |config|
  config.public_key = ENV.fetch("PAGOPAR_PUBLIC_KEY")
  config.private_key = ENV.fetch("PAGOPAR_PRIVATE_KEY")
end
```

El cliente y la validación funcionan en cualquier programa Ruby. El engine y el generador necesitan Rails.
