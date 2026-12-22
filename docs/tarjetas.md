---
title: Tarjetas guardadas
description: Catastro, cobro recurrente y preautorización con las tarjetas de tus clientes.
---
Para usar esta parte, Pagopar pide un contrato aparte y tener funcionando el circuito de pago normal. Consultá con su área comercial antes de empezar.

## 1. Registrar al cliente

`identificador` es el id del usuario en tu sistema y no se puede repetir. Se puede llamar cada vez sin que dé error.

```ruby
Pagopar.recurrent.add_customer(
  identificador: user.id, nombre_apellido: user.name, email: user.email, celular: user.phone
)
```

## 2. Catastrar la tarjeta

```ruby
response = Pagopar.recurrent.add_card(identificador: user.id, url: cards_url, proveedor: "uPay")
@form_id = response.resultado
```

Pagopar recomienda `"uPay"` para Visa y Mastercard; `"Bancard"` acepta también American Express y otras. La forma de mostrar el formulario depende del proveedor. Para uPay es un iframe:

```erb
<iframe src="https://www.pagopar.com/upay-iframe/?id-form=<%= @form_id %>"
        title="Agregar tarjeta" style="width: 100%; height: 600px; border: 0"></iframe>
```

Para Bancard se usa su biblioteca [bancard-checkout-js](https://github.com/Bancard/bancard-checkout-js), con `Bancard.Cards.createForm`. La gema no incluye un helper para ninguno de los dos.

## 3. Confirmar al volver

El cliente vuelve a `url` con `status=add_new_card_success` o `status=add_new_card_fail`. **En los dos casos** hay que confirmar:

```ruby
Pagopar.recurrent.confirm_card(identificador: user.id, url: cards_url)
```

Es el paso que más se olvida: sin él, el catastro queda incompleto.

## 4. Listar y cobrar

El `alias_token` que identifica a la tarjeta vence a los 15 minutos. Listá justo antes de cobrar y no lo guardes en tu base:

```ruby
cards = Pagopar.recurrent.cards(identificador: user.id).resultado
card = cards.first

payment.start_checkout!
Pagopar.recurrent.pay(
  identificador: user.id, tarjeta: card["alias_token"], hash_pedido: payment.pagopar_hash
)
payment.sync!
```

El cobro usa un pedido creado con `create_order`, igual que el checkout normal. Si `pay` termina en `Pagopar::ConnectionError`, consultá el pedido con `payment.sync!` antes de repetir el cobro.

## 5. Borrar

```ruby
Pagopar.recurrent.delete_card(identificador: user.id, tarjeta: card["alias_token"])
```

## Preautorizar

Reserva el monto en la tarjeta y lo cobra cuando confirmás. Según Pagopar, si no se confirma se cancela sola a los 30 días.

```ruby
Pagopar.recurrent.preauthorize(
  identificador: user.id, tarjeta: card["alias_token"], monto: 150_000,
  descripcion: "Reserva 88", id_transaccion: 88
)
```

Después cerrala con `confirm_preauthorization` o `cancel_preauthorization`. Los parámetros están en la [referencia](referencia.md).
