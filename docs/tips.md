---
title: Tips de implementación
description: Decisiones y errores que conviene resolver antes de que aparezcan con un cliente pagando.
---
## Diseño del pago

### Un `id_pedido_comercio` por intento

No se puede repetir, ni siquiera entre desarrollo y producción, porque Pagopar usa el mismo servidor para los dos. Usá el id de una tabla `payments`. Si probás desde varias bases de datos, poné un prefijo distinto en cada una, como `dev-ana-15`.

### Consultá antes de entregar

El token de la notificación firma el hash del pedido, no `pagado` ni `monto`. Usá el aviso para disparar `Pagopar.client.order` y decidí con esa respuesta. El detalle está en [Notificaciones](notificaciones.md).

### Un pedido puede pagarse días después

Con efectivo o transferencia, el cliente sale del checkout sin haber pagado. No canceles el pedido porque volvió con el pago pendiente: esperá hasta `fecha_maxima_pago`. Definí qué pasa con el stock reservado durante ese tiempo.

### La página de resultado no confirma nada

El hash viaja en la URL y cualquiera puede volver a abrirla. Mostrá el estado que tenés guardado o disparalo desde un job, sin asumir que volver significa haber pagado.

## Fechas y montos

### Mandá la fecha en hora de Paraguay

Rails trabaja en UTC por defecto y la gema manda la hora tal como la recibe, sin zona. `2.days.from_now` en UTC queda corrido varias horas. Convertila:

```ruby
expires_at = 2.days.from_now.in_time_zone("America/Asuncion")
```

Paraguay usa UTC-3 todo el año desde octubre de 2024. Si tu servidor tiene datos de zonas horarias viejos, va a calcular mal una parte del año: mantené actualizados `tzdata` del sistema o la gema `tzinfo-data`.

### Hacé que los ítems sumen el total

`monto_total` tiene que ser la suma de los `precio_total`. Si hay envío o descuento, agregalos a los ítems. `precio_total` es el importe de la línea completa, no el precio unitario.

### Usá enteros

El guaraní no tiene decimales. La gema firma `150000.0` como `"150000"`, el formato que espera Pagopar, pero en tu base conviene guardar enteros.

## Rails

### Apagá Turbo en el botón de pago

El controlador responde con una redirección a `pagopar.com`. Turbo intenta seguirla con `fetch` y el navegador la bloquea, así que parece que el botón no hace nada. Poné `form: { data: { turbo: false } }` en el `button_to`.

### `allow_other_host: true`

Rails bloquea las redirecciones a otros dominios. Habilitala solo para `Pagopar.checkout_url`, nunca para una URL que venga por parámetro.

### No desactives CSRF en tu app

El engine usa `ActionController::API`, que no exige el token CSRF. No hace falta un `skip_before_action` en tus controladores.

### Montá el engine antes de las rutas comodín

Si tenés algo como `get "*path"` o un CMS que captura todo, `mount Pagopar::Engine` tiene que ir arriba.

## Errores y red

### El callback se va a repetir

Pagopar reintenta cada 10 minutos si no recibe `200` y puede mandar el mismo aviso más de una vez. `sync!` usa `with_lock` y sale si el pago ya está cerrado.

### Respondé rápido

Encolá un job y terminá. Si consultás a Pagopar dentro del callback, una demora de ellos se convierte en un error tuyo y en otro reintento.

### Un error puede venir con HTTP 200

Pagopar informa los problemas con `"respuesta": false`. La gema lo convierte en `Pagopar::ApiError`, así que con un `rescue` alcanza.

## Datos del comprador

### Pedí documento y teléfono antes de pagar

`nombre`, `email`, `documento` y `telefono` son parte del pedido. Validalos en tu checkout: es mejor un error en tu formulario que uno de la API cuando el cliente ya decidió pagar.
