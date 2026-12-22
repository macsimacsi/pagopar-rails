---
title: Integrar con un agente de código
description: Qué leer, qué pedirle y qué decisiones no delegar si integrás la gema con un agente.
---
pagopar-rails es un proyecto **AI-first**: la documentación está pensada para que la use una persona o un agente de código, sin una versión de menor calidad para ninguno de los dos.

## Qué leer

| Recurso | Cuándo usarlo |
|---|---|
| [AGENTS.md](../AGENTS.md) | Siempre. Son las reglas de integración y de contribución |
| `llms.txt` | Índice corto con un enlace a cada página en Markdown |
| `llms-full.txt` | Toda la documentación en un archivo, para agentes sin navegación |
| La carpeta `docs/` de la gema | Sin internet y en la versión exacta que tenés instalada |

Con la gema instalada, los archivos están en tu máquina:

```sh
ls "$(bundle show pagopar-rails)/docs"
```

## Pedido para copiar

```text
Integrá Pagopar en esta app Rails con la gema pagopar-rails.

1. Agregá la gema al Gemfile desde github: "macsimacsi/pagopar-rails" y corré bundle install.
2. Leé AGENTS.md y docs/inicio-rapido.md, docs/notificaciones.md y docs/tips.md
   dentro de la carpeta que devuelve `bundle show pagopar-rails`.
3. Mostrame un plan corto antes de tocar código: qué modelo representa el pedido,
   dónde va el botón de pago y qué migraciones hacen falta.
4. Implementalo con tests, siguiendo docs/pruebas.md.
5. No escribas claves en el código ni llames a los servidores de Pagopar.
   Al final decime qué tengo que cargar yo en las credenciales y en el panel de Pagopar.
```

Sumá un archivo de reglas en tu app si vas a trabajar seguido con el agente. Alcanza con una línea en tu `AGENTS.md`: "Para pagos, seguí el AGENTS.md de la gema pagopar-rails".

## Qué revisar en lo que te entrega

- El pedido se marca como pagado solo desde una consulta con `Pagopar.client.order`, nunca desde la página de resultado.
- Hay un registro por intento de pago y se compara el monto.
- El callback se puede llamar dos veces sin efectos duplicados.
- `fecha_maxima_pago` va en hora de Paraguay y el botón de pago no usa Turbo.
- Existe el job de conciliación y está programado.
- No hay claves en el código, en los tests ni en los logs.

## Qué no delegar

Cargar claves de producción, cambiar de entorno en el panel, hacer reversas reales y pagar pedidos de prueba con dinero son decisiones de una persona.
