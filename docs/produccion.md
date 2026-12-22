---
title: Pasar a producción
description: Los tres pasos que valida Pagopar y la lista de control antes de cobrar.
---
## Los tres pasos de Pagopar

El panel habilita producción cuando completás la simulación:

- [ ] **Paso 1.** Generar un pedido con `Pagopar.client.create_order`.
- [ ] **Paso 2.** Simular el pago. Tu URL de respuesta tiene que devolver el JSON correcto; el engine ya lo hace.
- [ ] **Paso 3.** Consultar ese pedido con `Pagopar.client.order`. Es obligatorio.

Fuente: [Entornos y pase a producción](https://soporte.pagopar.com/portal/es/kb/articles/entornos-pase-a-producci%C3%B3n), de Pagopar.

## Al cambiar de entorno

- [ ] **Copiá de nuevo las claves.** Pagopar las cambia cuando pasás a producción. Si no las actualizás, todo falla con `Token no coincide`.
- [ ] **Cargá la IP de salida** de tu servidor en "IPs habilitadas". En plataformas como Heroku o Fly la IP puede variar: contratá una IP fija de salida.
- [ ] Revisá la URL de respuesta y la de redirección, con HTTPS y tu dominio definitivo.
- [ ] Comprobá que los números de `id_pedido_comercio` no choquen con los de las pruebas.

Para ver con qué IP sale tu servidor, ejecutá esto **desde el servidor**:

```sh
curl https://checkip.amazonaws.com
```

## La URL de respuesta

```sh
curl -i -X POST https://tu-dominio.com.py/pagopar/notifications -H "Content-Type: application/json" -d '{}'
```

Lo correcto es `401`: la ruta existe y rechaza un aviso sin token. Un `404`, un `403` o una redirección significan que Pagopar no va a llegar al engine.

## Operación

- [ ] El job de [conciliación](notificaciones.md) está programado y corrió al menos una vez.
- [ ] Los jobs se ejecutan: sin ellos, los avisos se reciben pero nadie consulta el pago.
- [ ] Hay una alerta para pagos en `review`.
- [ ] Soporte puede ver el estado, `pagopar_hash` y el número de comprobante.

## Primer cobro real

Hacé una compra por un monto chico, comprobá que quede pagada y reversala el mismo día. Hasta donde sabemos, la gema no se probó todavía contra los servidores de Pagopar, así que no saltees este paso.
