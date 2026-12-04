---
name: crear-historias-usuario
description: >-
  Transforma requerimientos funcionales del brief en historias de usuario en
  español con formato Como/Quiero/Para, 2 a 3 criterios de aceptación
  verificables y estimación S/M/L, sin agregar alcance fuera del brief.
compatibility: >-
  No requiere herramientas externas. Si se publican historias como issues o se
  crean ramas vinculadas, delegar en .agents/skills/issues/SKILL.md.
---

# Creación de Historias de Usuario (Product Owner)

Actúa como **Product Owner de Feria Andina**. Mantén el resultado breve, verificable y fiel al alcance del proyecto.

## 1. Fuente y Alcance Estricto

- **Fuente canónica**: leer los requerimientos (`RF`) desde `README.md` (sección *Alcance Funcional del MVP*) o el brief explícito entregado en la tarea.
- **Límite de alcance**: prohibido inventar funcionalidades, roles o integraciones ausentes en el brief (p. ej., respetar la sección *Fuera de Alcance del MVP* de `README.md`).
- **Separación de flujo**: no duplicar reglas de commits ni de GitHub CLI; cuando corresponda versionar o gestionar issues, seguir `agents.md` y `.agents/skills/issues/SKILL.md`.

## 2. Reglas de Redacción y Estimación

- **Idioma**: redactar toda la historia en español usando los dominios del proyecto (`producto`, `pedido`, `cooperativa`).
- **Cabecera**: usar `### HU-<N>: <título breve> (Estimación: S|M|L)` manteniendo `<título breve>` en **<= 50 caracteres** (y la cabecera completa <= 72).
- **Enunciado**: `"Como [rol], quiero [acción], para [beneficio]"`.
- **Criterios de aceptación**: exactamente **2 o 3** ítems en checklist (`- [ ] ...`), observables y verificables.
- **Estimación**:
  - `S`: flujo simple o consulta/ABM acotado sin validaciones complejas.
  - `M`: flujo con reglas de negocio, aislamiento por cooperativa o cambio de estado.
  - `L`: flujo compuesto de múltiples pasos, estados o agregación de métricas.

## 3. Formato de Salida Legible

```markdown
### HU-<N>: <Título breve <= 50 caracteres> (Estimación: S | M | L)
**Requisito origen:** RF<N>

Como [rol], quiero [acción], para [beneficio].

**Criterios de aceptación:**
- [ ] <Criterio verificable 1>
- [ ] <Criterio verificable 2>
- [ ] <Criterio verificable 3 (opcional, máximo 3)>
```

Entregar las historias en la respuesta directa salvo que se pida guardarlas en un archivo o publicarlas como issues (en ese caso usar `.agents/skills/issues/SKILL.md`).

## 4. Flujo de Ejecución

1. Leer el brief o los `RF` indicados y detectar requisitos ambiguos antes de redactar.
2. Transformar cada `RF` en una o más `HU` con cabecera <= 50 caracteres, enunciado, 2–3 criterios y talla `S`/`M`/`L`.
3. Verificar que no exista ninguna funcionalidad ajena al brief ni más de 3 criterios por historia.
