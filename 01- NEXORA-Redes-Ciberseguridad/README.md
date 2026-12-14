[![Cisco Packet Tracer](https://img.shields.io/badge/Cisco-Packet_Tracer_9.0.1-1BA0D7?logo=cisco&logoColor=white)](https://www.netacad.com)
# NEXORA: red empresarial segura y respuesta a incidentes

**Categoría:** Redes y ciberseguridad
**Contexto:** Fundamentos de Ciberseguridad (ING-ICS320-01), INTEC. Proyecto grupal de 4 integrantes; Actividades 4 y 5 del mismo proyecto.
**Herramientas:** Cisco Packet Tracer 9.0.1

## Problema
Una organización necesitaba una red segmentada y segura, y una respuesta ordenada ante un incidente simulado: un equipo de Operaciones (192.168.40.10) alcanzaba los servidores de base de datos por una excepción no autorizada en una ACL de R1, y el servicio DNS estaba caído.

## Objetivo
Construir la infraestructura, detectar y contener el incidente sin apagar servicios críticos, y recuperar y validar.

## Mi contribución
Diseño e implementación de la infraestructura (VLAN, HSRP, ACL, ASA, SSH, DMZ) 

## Solución técnica
- 2 routers Cisco 2911 con HSRP, 4 switches 2960 y firewall ASA 5506-X, en 10 segmentos (VLAN 10–100), con 8 servidores y 12 equipos finales.
- Controles: ACL por VLAN, SSH solo desde la VLAN de gestión, DMZ publicada a través del ASA.
- Respuesta al incidente (detección, análisis, contención, erradicación, recuperación, validación): comparé las ACL de R1 y R2 y sus contadores, aislé el equipo con `deny ip host 192.168.40.10 any` en ambos routers, eliminé la causa y añadí la ACL `PROTEGER_BD` como segunda capa.

![Diagrama lógico de NEXORA](https://github.com/ECarrasco22/Portafolio-Ing-Sistemas/blob/main/01-%20NEXORA-Redes-Ciberseguridad/evidencias/Imagen%20representaci%C3%B3n%20sistema%20de%20red.jpeg)
Diagrama lógico de la Actividad 5. La topología real de Packet Tracer está en `evidencias/Topología.png`.

## Evidencias
- `docs/`: informe técnico A5 y presentación A4 (versiones públicas)
- `pkt/`: 4 archivos `.pkt` (base, incidente, contención, recuperado)
- `evidencias/`: 42 capturas y diagrama
- `comandos/`: comandos de cada fase

## Resultados
Servicios recuperados y validados con las mismas pruebas. Al repetir el error original a propósito, la base de datos siguió bloqueada (4 coincidencias en `PROTEGER_BD`).

## Limitaciones
- Packet Tracer no ejecuta un motor SQL ni malware real.
- El compromiso del equipo y la caída del DNS son representaciones del escenario.
- No fue un incidente de una empresa real.
- ASA-BACKUP no tiene alta disponibilidad funcional demostrada.
- El acceso a la BD se probó por alcanzabilidad ICMP, no con consultas SQL.
- Algunas celdas de la tabla de validación son deducidas, no ejecutadas.

## Cómo revisarlo
1. Instalar Cisco Packet Tracer 9.0.1.
2. Abrir los `.pkt` de `pkt/` según el estado a revisar.
3. Seguir los comandos de `comandos/` y compararlos con las capturas.
