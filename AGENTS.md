# AGENTS.md

Instrucciones para agentes de código. pagopar-rails es una gema de Ruby on Rails para cobrar con Pagopar en Paraguay. No es un producto oficial de Pagopar.

## Si estás integrando la gema en una app

Leé en este orden: [inicio-rapido](docs/inicio-rapido.md), [notificaciones](docs/notificaciones.md), [tips](docs/tips.md). Para nombres y parámetros exactos, [referencia](docs/referencia.md). Todo está también dentro de la gema instalada: `bundle show pagopar-rails`.

### Reglas

- Marcá un pedido como pagado solo con la respuesta de `Pagopar.client.order`. El token de la notificación firma el hash, **no** `pagado` ni `monto`.
- Usá un `id_pedido_comercio` único **por intento de pago**. Tampoco se puede repetir entre desarrollo y producción.
- Compará `monto` con el monto que guardaste al crear el pago.
- En `on_notification` encolá un job y terminá. Pagopar reintenta cada 10 minutos si no recibe `200`, así que el job tiene que ser idempotente.
- Mandá `fecha_maxima_pago` en hora de Paraguay: `in_time_zone("America/Asuncion")`.
- Los `precio_total` de los ítems tienen que sumar `monto_total`.
- Redirigí con `allow_other_host: true` y apagá Turbo en el formulario de pago.
- Un pedido puede pagarse días después. No lo canceles porque el cliente volvió sin pagar.
- Después de catastrar una tarjeta llamá siempre a `confirm_card`. El `alias_token` vence a los 15 minutos: no lo guardes.

### Sin verificar o sin implementar

- La gema se probó con respuestas simuladas, no contra los servidores de Pagopar.
- La gema no incluye un helper para el formulario de catastro de tarjetas.
- La documentación de Pagopar usa `resultado` en la notificación y un ejemplo usa `result`; la gema acepta los dos.

Si la tarea depende de uno de estos puntos, decíselo a la persona. No lo des por resuelto.

### Lo decide una persona

Cargar claves, usar el entorno de producción, reversar pagos reales y el pase a producción en el panel de Pagopar. No escribas claves en el código, en los tests ni en los logs. No llames a los servidores de Pagopar para probar: usá los ejemplos de [pruebas](docs/pruebas.md).

## Si estás cambiando la gema

```sh
bundle install
bundle exec rake test       # incluye los tests de la documentación
bundle exec rubocop
bundle exec ruby site/build.rb  # genera la web en _site/
```

- `token.rb`: firmas SHA1. El formato del monto imita a PHP (`strval(floatval(...))`); no lo cambies sin una fuente.
- `client.rb` y `recurrent_client.rb`: una operación por método, sin reglas de negocio.
- `notification.rb` y `app/controllers/pagopar/notifications_controller.rb`: validación y entrega del aviso.

- Sin dependencias HTTP: el cliente usa `Net::HTTP`.
- La gema no toca la base ni decide qué es un pedido. Eso es de la app.
- Las otras gemas de la familia no comparten código a propósito. No agregues un núcleo común.
- Un cambio de comportamiento necesita test, una línea en `CHANGELOG.md` y la página de `docs/` que corresponda.
- Citá la fuente de cualquier dato nuevo sobre la API de Pagopar. Si no se verificó, escribilo así.

## Documentación

- `docs/*.md` es la única fuente. La web, `llms.txt` y `llms-full.txt` se generan; no los edites.
- Las páginas nuevas necesitan `title` y `description`, y un lugar en `nav` de `site/site.yml`.
- `test/docs_test.rb` revisa la sintaxis de los bloques Ruby, que los métodos existan y los enlaces internos.
- Escribí en español rioplatense, con voseo. No prometas soporte oficial ni inventes usuarios, métricas o testimonios.
