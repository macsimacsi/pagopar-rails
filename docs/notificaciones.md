---
title: Notificaciones y consulta
description: Qué valida la gema cuando avisa Pagopar y por qué conviene consultar antes de entregar.
---
Cuando cambia un pedido, Pagopar hace un `POST` a tu URL de respuesta. El engine valida el token, llama a tu código y devuelve el mismo `resultado` que recibió, como pide Pagopar.

## Qué hace el engine

1. Calcula `sha1(clave_privada + hash_pedido)` y lo compara con el token.
2. Si no coincide, responde `401` y no llama a nada.
3. Si coincide, publica `notification.pagopar` y llama a `on_notification`.
4. Responde `200` con el `resultado`.

Si no recibe un `200`, Pagopar vuelve a intentar cada 10 minutos. Un error en tu callback devuelve `500` y provoca el reintento.

## El token no firma el pago

El token cubre **solo el hash del pedido**. No cubre `pagado` ni `monto`, y es el mismo en todas las notificaciones de ese pedido. Demuestra que el aviso es sobre un pedido tuyo, pero no que esté pagado por el monto correcto.

Por eso el [primer pago](inicio-rapido.md) usa el aviso para disparar `Pagopar.client.order`. La respuesta de esa consulta la pedís vos, directamente a Pagopar.

## Datos disponibles

| Método | Contenido |
|---|---|
| `paid?` | `pagado` es verdadero y el pedido no está cancelado |
| `cancelled?` | `cancelado` es verdadero |
| `hash_pedido`, `numero_pedido` | Identificadores en Pagopar |
| `monto`, `forma_pago`, `fecha_pago` | Detalle del pago |
| `numero_comprobante_interno` | Comprobante para reclamos |
| `ultimo_mensaje_error` | Motivo del último intento fallido |

## Con eventos en lugar de callback

```ruby
ActiveSupport::Notifications.subscribe("notification.pagopar") do |event|
  notification = event.payload[:notification]
  Rails.logger.info("Pedido #{notification.numero_pedido}: pagado=#{notification.paid?}")
end
```

## Conciliar los pendientes

Los reintentos ayudan, pero no reemplazan una consulta propia. Este job revisa los pedidos abiertos y vence los que pasaron su fecha:

```ruby
# app/jobs/reconcile_payments_job.rb
class ReconcilePaymentsJob < ApplicationJob
  def perform
    Payment.pending.where.not(pagopar_hash: nil).where(created_at: ..10.minutes.ago).find_each do |payment|
      payment.sync!
      payment.update!(status: "expired") if payment.pending? && payment.expires_at < 1.hour.ago
    rescue Pagopar::Error => e
      Rails.error.report(e, handled: true, context: { payment_id: payment.id })
    end
  end
end
```

Programalo cada pocos minutos. Con Solid Queue:

```yaml
# config/recurring.yml
production:
  reconcile_payments:
    class: ReconcilePaymentsJob
    schedule: every 10 minutes
```

Un pedido vencido igual acepta `sync!`, así que un pago que se acredite tarde queda registrado si llega su notificación.
