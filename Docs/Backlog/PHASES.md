# Gacha Legends — fases de implementación

Este plan reúne todas las prioridades acordadas. Las fases pueden avanzar en paralelo cuando no compartan dependencias, pero no se debe habilitar una función antes de completar sus criterios de aceptación.

## P0 — Seguridad, integridad y base de trabajo

- [x] **Revisado:** árbol completo del repositorio inspeccionado y rutas principales de instalación corregidas; seguir auditando documentos al añadir sistemas.
- [~] **Auditoría parcial:** contratos principales documentados en DATA_OWNERSHIP.md; falta revisar cada acción de Characters/Summon/Shop.
- [x] **Revisión estática del árbol:** existe un único PlayerData; remotes se agrupan por sistema. Validación final en Studio pendiente.
- [x] **Documentado:** DATA_OWNERSHIP.md contiene el mapa de ownership y remotes.
- [ ] Definir experiencia de prueba separada para DataStore y migraciones.
- [x] **Documentado:** backlog y checklist Studio separan implementación, integración y pruebas.
- [~] **Auditoría parcial:** grants por defecto, reset de roster, setter Ultimate y rate limits de Missions/Lobby corregidos; falta auditoría completa de todos los remotes y compras.

**Aceptación:** mapa de dependencias actualizado, sin contradicciones de rutas, y cada servicio nuevo tiene propietario de datos/validación definido.

## P1 — UI principal, Home y teléfono R6

- [x] **Implementado en GitHub:** actualizar tokens compartidos Theme a carbón/negro, superficies grafito, dorado cálido y texto claro. Pendiente validación visual en Studio.
- [~] **En desarrollo:** HomeScreen alineado en GitHub con paleta carbón/dorado; falta revisión completa de jerarquía, espaciado, responsive y legibilidad en Studio.
- [ ] Revisar navegación y estado seleccionado, cierre, retorno a Home y accesibilidad táctil.
- [ ] Verificar adaptadores Characters/Summon/Shop sin alterar sus sistemas.
- [x] **Implementado en GitHub:** paleta carbón/dorado aplicada a Missions, Battle Pass, Game Modes, Enchantment, Team y páginas futuras. Validación visual en Studio pendiente.
- [ ] Crear estados vacíos, carga, error, confirmación y bloqueo para cada pantalla.
- [~] **Implementado en GitHub:** Feature Pages y Game Modes adaptan layout a pantallas estrechas; pruebas de resolución en Studio pendientes.
- [ ] Probar PhonePropFactory de forma aislada en R6 y ajustar agarre/orientación.
- [ ] Crear/publicar animaciones R6 Phone_Open, Phone_Idle y Phone_Close; registrar IDs reales.
- [ ] Implementar controlador de teléfono/cámara/movimiento con restauración segura ante cierre, muerte y respawn.
- [ ] Integrar teléfono físico con Home solo después de aprobar la prueba aislada.

**Aceptación:** navegación completa sin duplicar ScreenGuis; UI legible en resoluciones objetivo; teléfono abre/cierra sin dejar cámara o controles bloqueados.

## P2 — Integración de sistemas existentes

- [ ] Probar carga/guardado de PlayerData, autosave, salida, reingreso y fallos de DataStore.
- [ ] Probar Characters: roster, equipo, armas, stats, upgrades, ascensiones y validación de servidor.
- [~] **Auditoría estática:** SummonServer conserva el flujo y bloqueo Busy con rollback; falta prueba de banners, costes, pity, 50/50, historial y rotación en Studio.
- [x] **Confirmado por código:** ambos requieren el mismo ServerScriptService.StellarServer.PlayerData; pruebas de concurrencia y persistencia pendientes.
- [ ] Probar Lobby: prompts, cooldowns, destinos, regreso y solicitudes de UI.
- [x] **Resuelto:** se eliminó el módulo de rotación duplicado y el require sin uso; SummonServer conserva la implementación activa.
- [ ] Probar Shop UI sin habilitar compras ficticias.

**Aceptación:** flujos heredados conservados, datos persistentes y sin errores/duplicados en Output.

## P3 — Loop principal Tower Defense

- [x] **Implementado en GitHub:** MatchService y MatchServer server-authoritative con IDs de partida, estado y validación de inicio.
- [~] **Implementado en GitHub:** MatchConfig y contrato de mapa/waypoints; falta autoría de mapas y balance.
- [~] **Implementado en GitHub:** EnemyService y catálogo de enemigos por categorías; faltan modelos, roster y pesos de aparición aprobados.
- [x] **Implementado en GitHub:** EnemyService incluye spawn, movimiento, vida, daño, muerte y daño a base.
- [x] **Implementado en GitHub:** HordeService mantiene spawns aleatorios continuos durante 180 segundos, usa pesos relativos y genera el jefe de horda o jefe final al cierre. Falta configurar el total de hordas y aprobar pesos/cadencia.
- [x] **Implementado en GitHub:** validación de propiedad/equipo, BuildArea, distancia, coste, límite y separación.
- [x] **Implementado en GitHub:** targeting de enemigo más cercano, alcance, cooldown y daño server-side. Prioridades configurables pendientes.
- [ ] Implementar habilidades activas/pasivas y efectos con validación de servidor.
- [~] **Implementado en GitHub:** UnitUpgradeService valida ownership, nivel, stats/coste de upgrade y venta; reembolso configurable permanece en 0. Faltan niveles/precios aprobados y UI.
- [ ] Implementar condición de victoria/derrota y salida/reconexión.
- [x] **Implementado en GitHub:** MatchRewards persiste Oro y llama a RecordMatchCompletion con GUID del servidor; tabla de recompensas está en cero.
- [~] **Implementado en GitHub:** despliegues, derrotas de enemigos, hordas y final de partida llaman a MissionService; falta probar con partidas reales.
- [~] **Implementado en GitHub:** MatchClient muestra horda, base, monedas, unidades y resultado; falta interfaz de selección/colocación.
- [~] GUID de match y claims de misión idempotentes; faltan telemetría y QA anti-exploit.

**Aceptación:** partida completa reproducible con despliegue, hordas continuas, jefes, combate, victoria/derrota y recompensa persistida sin confianza en el cliente.

## P4 — Progresión y economía

- [ ] Conectar eventos reales (unidades desplegadas, enemigos derrotados, oleadas y upgrades) al MissionService.
- [ ] Conectar fin de partida validado a RecordMatchCompletion con ID único de servidor.
- [ ] Implementar grants de Battle Pass con claves de recompensa reales.
- [~] **Parcial:** Codes ya usa ledger idempotente y rollback; Battle Pass todavía requiere grant adapters, catálogo de assets y claims persistentes.
- [~] **Implementado en GitHub:** ShopClient lista skins desde CharacterSystemConfig y llama a PurchaseSkin server-side; catálogo aún vacío. Faltan artículos y precios aprobados.
- [~] **Parcial:** compras de skins por moneda interna ya validan propiedad, precio, saldo y rollback en CharactersServer. Compras Robux/ProcessReceipt y otros productos siguen pendientes.
- [~] **Implementado en GitHub:** CodeService/CodeServer con formato, expiración, cooldown, ledger por jugador, rewards permitidos y rollback; catálogo sin códigos activos. Falta poblarlo con códigos/recompensas oficiales y probar.
- [ ] Revisar fuentes/sumideros de monedas, recompensas, costes y límites.
- [ ] Crear herramientas/configuración para temporadas y rotación de misiones.
- [ ] Implementar XP/nivel de cuenta y progresión general si el diseño final lo requiere.

**Aceptación:** ninguna moneda/recompensa se concede por solicitud directa del cliente; claims y compras son idempotentes y auditables.

## P5 — Destinos y sistemas sociales/contenido

- [ ] Preparar mapas y destinos reales para cada Game Mode.
- [ ] Configurar PlaceIds reales solo cuando los Places estén publicados.
- [ ] Implementar Index de personajes, enemigos, jefes y contenido descubierto.
- [ ] Implementar Events con calendario, requisitos, progreso y recompensas temporales.
- [ ] Implementar Raids: grupos, jefes, fases, participación, resultado y recompensas.
- [ ] Implementar Guild: creación, miembros, permisos, contribuciones, misiones y ranking.
- [~] **Implementado en GitHub:** ProfileService/ProfileScreen muestra nombre, nivel, EXP, personajes, armas, skins y monedas existentes; faltan estadísticas de combate, nametags y personalización.
- [~] **Implementado en GitHub:** SettingsService/SettingsScreen guarda volumen, screen shake, damage numbers y reduced effects. Faltan hooks de aplicación real a SoundGroups, cámara y VFX.
- [ ] Definir sistemas faltantes de lobby (NPCs, laboratorio, costura, milestones, AFK y recompensas) según diseño aprobado.
- [ ] Conectar cada terminal física a una ruta registrada y permisos de servidor.

**Aceptación:** cada destino habilitado tiene backend real, reglas, datos persistentes y pruebas; lo incompleto permanece deshabilitado.

## P6 — Arte, audio y presentación

- [ ] Crear modelos 3D finales de personajes para ViewportFrames.
- [ ] Crear modelos de enemigos y jefes.
- [ ] Crear iconos de unidades, armas, monedas, objetos y materiales.
- [ ] Crear arte de banners y eventos.
- [ ] Crear VFX de ataques, habilidades, impactos, muerte y rarezas.
- [ ] Crear animaciones de unidades/enemigos y animaciones UI necesarias.
- [ ] Añadir SFX/UI feedback, música de lobby y música de combate con assets autorizados.
- [ ] Definir iluminación, atmósfera y optimización del lobby/mapas.
- [ ] Revisar accesibilidad visual, contraste y feedback de acciones.

**Aceptación:** todo asset usado tiene fuente/ID válido, licencia/permiso adecuado y presupuesto de rendimiento comprobado.

## P7 — QA, rendimiento y lanzamiento

- [ ] Test funcional de cada sistema en servidor + varios clientes.
- [ ] Test de DataStore, migraciones, fallos de guardado y rejoin.
- [ ] Test de exploits básicos: spam remotes, valores inválidos, duplicación de rewards y teleport requests.
- [ ] Test de latencia, desconexión y respawn durante partidas.
- [ ] Perfilado de memoria, CPU, física, replicación y UI.
- [ ] Optimizar modelos, VFX, animaciones y streaming del mapa.
- [ ] Balancear dificultad, economía, drops y progresión.
- [ ] Añadir manejo de errores y recuperación de sesión.
- [ ] Preparar checklist de publicación, configuración de Places y permisos.
- [ ] Ejecutar prueba cerrada y registrar bugs antes de lanzamiento.

**Aceptación:** checklist completo, sin bugs críticos abiertos y con resultados de pruebas documentados.

## Dependencias críticas

- El loop Tower Defense (P3) debe existir antes de conectar progresión real de misiones y Battle Pass (P4).
- No habilitar Battle Pass claims antes de tener assets y grant adapters.
- No habilitar Shop/Codes antes de tener catálogo/reglas y validación de servidor.
- No habilitar Game Modes antes de que sus destinos/PlaceIds reales estén preparados.
- El teléfono cinematográfico depende de la prueba del prop R6 y de animaciones publicadas.
- Guild/Raids/Events necesitan modelos de datos y ownership definidos antes de construir UI final.
