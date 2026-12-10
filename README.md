# Carnet digital AlitasCk

Portal veterinario abierto para dueños de mascotas, médicos y refugios, conectado con **Alison**, la asistente de WhatsApp de AlitasCk (Manta · Montecristi · Portoviejo).

Hecho en el **Supabase Builder Day × Codex Community: Manta** (10 de diciembre de 2026).

**Demo:** abre `index.html` o la página de GitHub Pages del repositorio.
Acceso de prueba: `0991234567` o `0987654321`, código `1234`.

## Qué hace

| Sección | Para quién | Qué ve o hace |
|---|---|---|
| Cliente | Dueño de la mascota | Entra con su teléfono y un código que le manda Alison. Ve la próxima consulta, la próxima vacuna, la curva de peso, las vacunas y desparasitaciones, y el historial del médico. |
| Médico | Veterinarios | Registran motivo, diagnóstico, tratamiento, peso, vacuna y próxima cita. Al guardar, Alison avisa al dueño. Tienen la agenda de 14 días. |
| Alison | WhatsApp | Contesta "¿cuándo es la cita?", "¿qué vacuna le toca?" o "¿cuánto pesa?" con los datos reales y manda recordatorios a las 9:00. |
| Donaciones | Comunidad | Refugios de perritos, gatitos y aliados, con meta del mes, animales en cuidado y lo que necesitan. El aporte se registra y Alison manda la cuenta verificada o el punto de entrega; solo se suma cuando llega el comprobante. |
| Fondo solidario | Todos | Fondo 100 % transparente para refugios y animales en situación de calle. Libro público con cada entrada y salida (fecha, nombre público o Anónimo, concepto, destino, monto, estado), saldo, porcentaje ya usado en animales, casos de calle con meta y gasto, y reporte de nuevos casos. El teléfono del donante nunca se publica. |
| Stock del refugio | Todos | Inventario público de alimentos del futuro Refugio de fauna silvestre AlitasCk en Manantiales (proyecto: aves silvestres y rapaces, tortugas, iguanas, zarigüeyas, aves marinas): cantidad, consumo diario, días que alcanza cada alimento, nivel (bien / bajo / crítico), "lo que más falta", donación de alimento con aviso de Alison y movimientos públicos de entradas y consumo. |
| Mapa de rescatistas | Todos | Mapa de Manta (Leaflet + OpenStreetMap) con rescatistas independientes por barrio (nunca su casa), filtro por perros, gatos, aves y fauna silvestre, animales que tienen y cupos de hogar temporal. Registro de nuevos rescatistas tocando el mapa; quedan "por verificar" y el contacto es siempre por Alison. |

## Cómo se conecta

```
Médico (portal o !consulta en el grupo de WhatsApp)
        │
        ▼
Supabase (Postgres + Auth por teléfono + RLS)  ◄── n8n: Alison (WhatsApp, Green API)
        │                                              ▲
        ▼                                              │
Portal del cliente  ─── preguntas / recordatorios ─────┘
```

- `supabase/schema.sql`: tablas `duenos`, `mascotas`, `consultas`, `vacunas`, `pesos`, `citas`, `refugios`, `donaciones`, `casos_calle`, `fondo_movimientos` (lectura pública), `fondo_contactos` (privado), `rescatistas` (público) y `rescatistas_contacto` (privado), `stock_items` y `stock_movimientos` (públicos, con trigger que actualiza la cantidad al recibir), más las vistas `proximos`, `refugios_publicos`, `fondo_saldo` y `stock_publico` y las políticas RLS (cada dueño ve solo las mascotas de su número; el público ve solo refugios verificados).
- Alison corre en n8n con la service role key: lee `proximos` para responder y para el cron de recordatorios, y escribe consultas desde el grupo del equipo.

## Estado

Prototipo funcional en el navegador con datos de ejemplo (`localStorage`); las mascotas, dueños y refugios son ficticios. Siguiente paso: cambiar la capa de datos a `supabase-js` con el esquema incluido.
