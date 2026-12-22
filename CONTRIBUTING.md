# Cómo colaborar

Gracias por ayudar. Un reporte, una prueba o una corrección en la documentación valen tanto como el código.

## Lo que más falta

- Completar los tres pasos del panel de Pagopar y contar el resultado.
- Compartir una notificación real, sin datos personales, para usarla en los tests.
- Sumar un helper para el formulario de catastro de tarjetas.

## Contar una prueba

Abrí un [issue](https://github.com/macsimacsi/pagopar-rails/issues/new/choose) con la plantilla de prueba. **Nunca pegues claves, tokens, datos de tarjetas ni datos de clientes**: los issues son públicos. Si encontrás un problema de seguridad, usá el [reporte privado](https://github.com/macsimacsi/pagopar-rails/security/advisories/new) si está habilitado; si no, abrí un issue que solo pida un contacto, sin detalles.

## Mandar un cambio

1. Hacé un fork y creá una rama.
2. Corré `bundle exec rake test` y `bundle exec rubocop`.
3. Si cambia el comportamiento, sumá un test, una línea en `CHANGELOG.md` y actualizá `docs/`.
4. Citá la fuente de cualquier dato sobre la API de Pagopar. Si no lo verificaste, decilo.

Podés trabajar con un agente de código: las reglas están en [AGENTS.md](AGENTS.md). Revisá y entendé lo que mandás; la responsabilidad del cambio es tuya.

## Agregarte a la lista de colaboradores

En tu mismo pull request sumá tu usuario de GitHub en `contributors`, dentro de `site/site.yml`, y tu foto en la sección "Sumate" del README. Si ayudaste sin mandar código, pedilo en el issue y te agregamos.
