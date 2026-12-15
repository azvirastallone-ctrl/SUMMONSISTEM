# Gacha Legends — instalación y validación en Roblox Studio

Este documento es una lista de ejecución manual. GitHub no instala los archivos en Roblox Studio y este repositorio no puede afirmar que una prueba pasó sin resultados reales del entorno.

## Preparación

- [ ] Crear una experiencia/universe privado de pruebas separado del juego principal.
- [ ] Habilitar Studio API Services solo para el entorno de pruebas que corresponda.
- [ ] Hacer backup/export de la experiencia antes de instalar cambios.
- [ ] Copiar los módulos respetando `STUDIO_STRUCTURE.md`.
- [ ] Confirmar que no existan dos copias de PlayerData, SummonServer, CharactersServer o remotes.
- [ ] Abrir Output en cliente y servidor.

## UI / navegación

- [ ] Instalar ReplicatedStorage/GachaLegendsUI.
- [ ] Instalar Main en StarterPlayerScripts.
- [ ] Confirmar que GachaLegendsGui se crea una sola vez.
- [ ] Abrir y cerrar Home repetidamente.
- [ ] Navegar a cada destino registrado y volver a Home.
- [ ] Abrir Characters, Summon y Shop desde Home y desde terminales.
- [ ] Confirmar que la interfaz heredada aparece encima del shell y se cierra correctamente.
- [ ] Probar mouse, teclado, gamepad si está soportado y touch.
- [ ] Probar resoluciones/relaciones de aspecto distintas.
- [ ] Confirmar que no hay errores de require, nil indexing, eventos duplicados o conexiones acumuladas.

## Datos / sistemas heredados

- [ ] Probar primer ingreso y perfil nuevo.
- [ ] Probar perfil existente con campos antiguos.
- [ ] Probar salida y reingreso.
- [ ] Probar autosave y guardado al cerrar servidor.
- [ ] Probar fallo de DataStore y verificar rollback/estado coherente.
- [ ] Probar Characters sin alterar el roster de Summon.
- [ ] Probar Summon con saldo insuficiente, tirada simple/múltiple, pity y garantía.
- [ ] Confirmar que el cliente no puede establecer moneda, ownership o resultado de tirada.
- [ ] Probar prompts/cooldowns del Lobby y rutas a destinos válidos.
- [ ] No habilitar GlobalBannerRotations sin confirmar dependencia de SummonServer.

## Tower Defense

- [ ] Probar inicio de partida y asignación de jugadores.
- [ ] Probar selección/despliegue de unidades y rechazo de posiciones inválidas.
- [ ] Probar spawn/movimiento/daño/muerte de enemigos.
- [ ] Probar orden y duración de oleadas.
- [ ] Probar objetivos/base y condiciones de victoria/derrota.
- [ ] Probar habilidades, alcance, cooldown y daño calculado por servidor.
- [ ] Probar salida/respawn/desconexión durante partida.
- [ ] Confirmar que las recompensas solo se entregan una vez por resultado válido.

## Progresión y compras

- [ ] Probar progreso de misiones solo desde eventos de servidor.
- [ ] Probar claim repetido y claim fuera de periodo.
- [ ] Probar BP EXP y tope de nivel.
- [ ] Probar que recompensas sin assets reales no se pueden reclamar.
- [ ] Probar compra con receipt válido, receipt repetido y receipt fallido.
- [ ] Probar códigos expirados, inválidos, ya canjeados y spam.
- [ ] Verificar logs y rollback cuando falle una transacción.

## Multiplayer / rendimiento / lanzamiento

- [ ] Probar con varios clientes y un servidor local/publicado.
- [ ] Probar latencia y desconexiones.
- [ ] Revisar memoria, CPU, física, replicación y VFX.
- [ ] Revisar seguridad de RemoteEvents/RemoteFunctions.
- [ ] Registrar cada bug con pasos, resultado esperado, resultado real y Output.
- [ ] Guardar capturas o video de pruebas importantes.
- [ ] Actualizar el estado de la tarea en `Docs/Backlog/README.md` y `PHASES.md` solo con evidencia.

## Registro por prueba

| Fecha | Fase/sistema | Entorno | Resultado | Evidencia / errores |
| --- | --- | --- | --- | --- |
| Pendiente | — | — | No probado | — |
