# Tutorial de tCrossBar (fork FFXI) — en español

El addon sustituye la barra de macros de FFXI por una barra de iconos controlada
con el mando: **8 macros por combo**, mostradas en **una sola fila horizontal**,
con nombre, recast y costo de cada habilidad.

---

## 1. Instalación

**Opción A — ZIP (la más fácil):**
1. Descarga `tCrossBar-v2.22.zip` desde la sección *Releases* del repo.
2. Extrae el ZIP **dentro de la carpeta de Ashita** (la que contiene
   `ashita-cli.exe`). Debe quedar: `<Ashita>\addons\tCrossBar\...`
3. El ZIP ya incluye `gdifonts`, así que no hace falta git.
4. Borra la carpeta antigua `addons\crossbar` (si sigue ahí) para que no se
   cargen dos barras a la vez.

**Opción B — git:**
```
cd <Ashita>\addons
git clone --recursive https://github.com/kayin17-sketch/tCrossBar.git
```
(o si ya lo clonaste: `git submodule update --init --recursive`)

**Importante — el nombre de la carpeta:**
La carpeta debe llamarse **`tCrossBar`**. El addon busca sus recursos con
`addon.name` (`addons\tCrossBar\resources\...`); si renombras la carpeta a
`crossbar` deja de encontrar layouts y texturas.

**Cargar:** en el juego, `/addon load tCrossBar` (o `/addon load crossbar` si
mantuviste la carpeta vieja, pero verifica el punto anterior).

---

## 2. Configuración inicial (pestaña por pestaña de `/tc`)

Escribe **`/tc`** en el juego para abrir el menú de configuración.

### Pestaña *Layouts*
- **Single Layout** → selecciona **`ffxi`** (fila horizontal de 8 iconos).
- **Double Layout** → también `ffxi` (dos filas apiladas, solo si activas
  *Always Show Double*).
- **Scale** → tamaño de los iconos (pulsa **Apply** para verlo en vivo).
- **Allow Drag / End Drag** → activa/desactiva el arrastre de la barra
  (viene activado por defecto).
- **Refresh** → relee los archivos de layout si editaste algo a mano.

### Pestaña *Behavior*
- **LTRT Mode** → **`Single`** (una barra a la vez: L2 o R2).
- **Always Show Double** → **desmarcado** (si lo marcas, se ven las dos filas
  a la vez).
- **Combo Priority / Double Tap** → combos extra opcionales (L2+R2, doble
  toque de L2/R2).

### Pestaña *Controller*  ← la clave para que funcionen L2/R2
- Selecciona el mapeo que corresponda a tu mando:
  - **xbox** → mandos XInput (la mayoría de mandos USB/Bluetooth de Windows).
  - **dualsense** → mandos DirectInput (por defecto del addon).
  - **switchpro** → mando Pro de Switch.
- Pulsa **Apply**. Si el mapeo no coincide con tu mando, L2/R2 no se detectan
  y la barra "no cambia".

### Pestaña *Binding*
- Aquí se reasignan las teclas de combo: `ComboLeft` (L2), `ComboRight` (R2),
  `PreviousPalette` (L1), `NextPalette` (R1).

Cierra `/tc` cuando termines.

---

## 3. Cómo se usa en el juego

### Cambiar de barra
- **Mantén L2** → aparece la **fila 1** (8 macros).
- **Mantén R2** → aparece la **fila 2**.
- Al soltar, la barra desaparece (modo `Single`: nunca se ven las dos juntas).
- Con cada fila visible, los **botones frontales y la cruceta** activan el
  macro de cada hueco. El orden de la barra replica la disposición física
  del mando (de izquierda a derecha):
  1. Cruceta Izquierda  2. Cruceta Abajo  3. Cruceta Derecha  4. Cruceta Arriba
  5. X (Cuadrado)  6. A (Cruz ✕)  7. B (Círculo)  8. Y (Triángulo)

### Etiquetas de botón (shortcut)
- Cada botón muestra **en su esquina de abajo a la izquierda** el botón del
  mando que lo activa: **↑ ↓ ← →** (cruceta) e **Y / B / A / X** (frontales).
- Las etiquetas siguen tu **mapeo de mando**: si remapeas un hueco a otro
  botón, la etiqueta cambia sola (también con DualSense: △ ○ ✕ □).
- Se ven también en los **huecos vacíos**, para saber qué botón ocupará
  cada uno al asignar macros.
- Se activan o desactivan en `/tc` → *Components* → **Shortcut**.
- El temporizador de *recast* ahora se dibuja **arriba a la derecha**, para
  que no se solape con la etiqueta del botón.

### Asignar macros (modo binding)
- Mantén **L1+L2+R1+R2** a la vez → se abre la ventana de bindings.
- Pulsa la combinación + hueco que quieras asignar y elige el macro.
- **Scope** (alcance): primero rellena la **paleta** actual, luego los bindings
  de **job**, luego los **globales**. Lo más específico gana.
- Se puede navegar con mando (cruceta + confirmar/cancelar).

### Paletas
- **R2 + R1** → siguiente paleta. **L2 + L1** → paleta anterior.
- Comandos: `/tc palette add <nombre>`, `remove`, `rename`, `list`,
  `change <nombre>`, `next`, `previous`, `last`.

### Mover la barra
- **Arrastra la barra desde cualquier punto** (como la barra de macros de
  FFXI) hacia arriba/abajo donde la quieras. La posición se guarda sola.
- `/tc` → *Layouts* → **Allow Drag**: la barra **se fija visible** (aunque
  cierres el menú) y puedes arrastrarla en cualquier momento, sin mantener
  L2/R2. L2/R2 sigue cambiando de página mientras arrastras. **End Drag**
  devuelve la barra al modo normal (visible solo con L2/R2).
- Sin Allow Drag: **mantén L2 o R2** (la barra aparece) y arrastra con el
  ratón.
- Un **clic rápido** sin arrastrar activa el macro del hueco (ClickToActivate).
- Si algo no responde, la cola del log (`windower`/consola de Ashita) muestra
  líneas `tCrossBar: mouse-down …` y `tCrossBar: dragtest=…` con el punto
  pulsado, la posición de la barra y sus dimensiones.

### Otros
- `/tc hide` → oculta/muestra la interfaz sin dejar de activar macros.
- Iconos propios: `config\addons\tCrossBar\resources\` (p. ej.
  `abilities\16.png`), o bindings `ITEM:28540` / `STATUS:##`.
- Layouts propios: copia `resources\layouts\ffxi.lua` a
  `config\addons\tCrossBar\resources\layouts\`, edítalo y pulsa **Refresh**
  en `/tc`.

---

## 4. Solución de problemas

| Síntoma | Causa / arreglo |
|---|---|
| La barra **no es horizontal** | El layout activo no es `ffxi`: `/tc` → *Layouts* → Single Layout = `ffxi` → **Apply**. Si `ffxi` no aparece en la lista, tu copia es la de upstream (antigua): sustitúyela por el ZIP de release. |
| **L2/R2 no cambian** de barra | Mapeo de mando incorrecto: `/tc` → *Controller* → elige `xbox` (XInput) o `dualsense` (DirectInput) → **Apply**. Revisa también *Behavior* → LTRT Mode = `Single`. |
| Error **"Failed to load single layout"** | La carpeta no se llama `tCrossBar` (el addon busca recursos por `addon.name`), o falta `resources\layouts\ffxi.lua`. |
| Error de **`gdifonts`** al cargar (`require`) | El submodule viene vacío (ZIP sin git): `git submodule update --init --recursive`, o usa el ZIP de release (incluye gdifonts). |
| Se ven **dos barras** | *Always Show Double* activado, o hay dos carpetas del addon (`crossbar` y `tCrossBar`) cargadas a la vez: deja solo una. |
| La configuración "vuelve a lo de antes" | Los settings son **por personaje** (`config\tCrossBar\<personaje>_<servidor>\`): borra esa carpeta y reinicia Ashita para recuperar los defaults nuevos (ffxi + Single). |
| **No se ven las etiquetas** de botón (↑↓←→, Y/B/A/X) | *Components* → **Shortcut** desactivado en `/tc`, o el layout activo no es `ffxi` (los layouts `classic`/`compact` no llevan etiqueta de shortcut). |

---

## 5. Resumen rápido

1. Extrae el ZIP en la carpeta de Ashita → `addons\tCrossBar\`.
2. `/addon load tCrossBar`.
3. `/tc` → *Layouts*: **ffxi** + Apply → *Behavior*: **Single**, Always Show
   Double off → *Controller*: tu mapeo + Apply.
4. En el juego: **mantén L2** = barra 1, **mantén R2** = barra 2.
5. **L1+L2+R1+R2** para asignar macros. Arrastra la barra para moverla.
6. Cada botón muestra su **shortcut** (↑↓←→, Y/B/A/X) abajo a la izquierda.