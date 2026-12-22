---
title: Errores frecuentes
description: Del síntoma a la causa, con el arreglo para cada caso.
---
## Tres clases de error

```ruby
begin
  payment.start_checkout!
rescue Pagopar::ApiError => e
  e.message  # "Token no coincide"
  e.response # respuesta completa, con http_status y body
rescue Pagopar::ConnectionError
  # Timeout, DNS o TLS: no se sabe si Pagopar procesó el pedido.
end
```

`Pagopar::ConfigurationError` indica que falta una clave. Las tres heredan de `Pagopar::Error`.

## Síntomas

### `Token no coincide`

Casi siempre es una clave privada vieja: Pagopar la cambia al pasar a producción. Copiala otra vez desde el panel y reiniciá la app. La gema arma la firma, así que no la calcules a mano.

### El botón de pago no hace nada

En la consola del navegador vas a ver un error de CORS. Falta `form: { data: { turbo: false } }` en el `button_to`.

### `UnsafeRedirectError`

Falta `allow_other_host: true` en el `redirect_to`.

### El pedido vence antes de tiempo

`fecha_maxima_pago` se mandó en UTC. Usá `in_time_zone("America/Asuncion")`, como explican los [tips](tips.md).

### Funciona en tu máquina y falla en el servidor

En producción Pagopar controla la IP. Agregá la IP de salida del servidor en "IPs habilitadas".

### Las notificaciones llegan pero el pago sigue pendiente

Revisá que el proceso de jobs esté corriendo. Después consultá el pedido a mano:

```ruby
Pagopar.client.order("hash-del-pedido").resultado
```

### Las notificaciones dan 401

La clave privada del servidor no es la del entorno que manda el aviso, o la petición no viene de Pagopar.

### El cobro con tarjeta guardada falla

El `alias_token` vence a los 15 minutos. Volvé a listar las [tarjetas](tarjetas.md) y cobrá en el momento.
