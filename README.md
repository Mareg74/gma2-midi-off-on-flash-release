# Flash executor → MIDI Note On / Note Off (grandMA2)

grandMA2 onPC Lua plugin: on Flash **press**, send a MIDI **Note On**; on Flash **release**, send a MIDI **Note Off** of a **different** note.

Typical use: the same Flash that fires strobes on grandMA2 also starts / stops a Resolume Arena clip.

License: [MIT](LICENSE)

---

## English

### How it works

grandMA2 has no native “on release” for Flash keys. The plugin polls each mapped executor:

| Executor state | Object class | MIDI sent |
| --- | --- | --- |
| Flash **held** (sequence playing) | `CMD_CUE` | `MidiNote [ch].[note_on] [velocity_on]` |
| Flash **released** (sequence off) | anything else | `MidiNote [ch].[note_off] [velocity_off]` |

The lighting sequence itself is left untouched: no Cue CMD, no Off Cue.

MIDI is sent **only on press / release**, not while you hold the button.

### Requirements

1. **MIDI Out** in onPC: Setup → MIDI → select the output port (IAC / loopMIDI / interface).
2. Resolume Arena (or any MIDI host) listening on that port.
3. A MIDI monitor (MIDI Monitor, MIDI-OX, etc.) to verify notes while mapping.

### Installation

1. Open the **Plugins** pool in grandMA2.
2. Create a new plugin (or edit an empty slot).
3. Paste the contents of [`midi_off_on_flash.lua`](midi_off_on_flash.lua), or import the file.
4. **Edit the `CONFIG` table** at the top of the script (see below).
5. Store the plugin.

### Editing parameters (`CONFIG` table)

Everything you need to change is at the **top** of `midi_off_on_flash.lua`, in the `CONFIG` block.

```lua
local CONFIG = {
  poll_interval = 0.03,
  debug = false,
  mappings = {
    { executor = "1.201", midi_channel = 1, note_on = 36, note_off = 37 },
  },
}
```

#### `poll_interval`

| Value | Effect |
| --- | --- |
| `0.03` (default) | Snappy Flash, light load |
| `0.05` | A bit more latency, lighter |
| `0.02` | Tightest with video, a bit heavier |

#### `debug`

`true` = yellow command-line feedback on every press / release (`gma.feedback`). Useful while mapping Resolume, then turn it off.

#### `mappings`

```lua
{ executor = "1.201", midi_channel = 1, note_on = 36, note_off = 37 },
```

| Parameter | Required | Range | Role |
| --- | --- | --- | --- |
| `executor` | yes | `"page.exec"` | Flash executor to watch (`"1.201"` or `"Executor 1.201"`) |
| `midi_channel` | yes | `1`–`16` | MIDI output channel |
| `note_on` | yes | `0`–`127` | Note sent **on press** (Note On) |
| `velocity_on` | no | `0`–`127` | Press velocity (default `127`) |
| `note_off` | yes | `0`–`127` | Note sent **on release** (can differ from `note_on`) |
| `velocity_off` | no | `0`–`127` | Release velocity (default `0` = MIDI Note Off) |

Commands sent:

```text
MidiNote [midi_channel].[note_on]  [velocity_on]    // press
MidiNote [midi_channel].[note_off] [velocity_off]   // release
```

Example: press → `MidiNote 1.36 127` — release → `MidiNote 1.37 0`

### Resolume Arena

1. grandMA2 MIDI Out → same port as Resolume MIDI In (IAC Bus on macOS, loopMIDI on Windows).
2. In Resolume, enable MIDI on the composition / clip.
3. **Two different notes** (this plugin’s default idea):
   - Map `note_on` (Note On) to the clip **Trigger** / play.
   - Map `note_off` (Note Off, or Note On if you set `velocity_off = 127`) to **stop** (clip off, layer stop, or a black clip).
4. **Same note, Gate / Hold** in Resolume: set `note_off = note_on` and keep `velocity_off = 0`. Resolume then sees Note On on press and Note Off on release of the same note.

After any `CONFIG` change: **store** the plugin, then **restart** it (Off then Call).

### Usage

| Action | How |
| --- | --- |
| Start | Call / click the plugin |
| Stop | **Off Plugin** (cleanup) — required to stop the loop |

Put the plugin On in your startup (or Call it after loading the show). Flash the strobe executor as usual.

Command-line messages:

- `midi_off_on_flash: started (...)` — loop running
- `midi_off_on_flash: stopped` — loop stopped
- `invalid mapping` — bad `executor` / note / channel
- `already On at start` — that Flash was held when the plugin started; first MIDI will be the **release**

### Limitations (grandMA2)

- Detection uses the executor **playback** state (`Executor x.y Cue` → class `CMD_CUE`). The button must actually run a sequence (normal Flash on a stored cue). An empty executor will not trigger.
- Toggle / Go also look like “on” as long as the sequence is playing. This plugin is meant for **Flash** (or Temp) keys that go off on release.
- No SysEx via the GMA2 command line (Notes / ControlChange / ProgramChange only).
- Polling adds a few tens of milliseconds of latency (`poll_interval`). Fine for clip trigger, not for audio-rate MIDI.

---

## Français

### Principe

grandMA2 n’a pas d’événement natif « au relâchement » d’un Flash. Le plugin lit en boucle l’état de chaque exécuteur mappé :

| État de l’exécuteur | Classe d’objet | MIDI envoyé |
| --- | --- | --- |
| Flash **maintenu** (séquence en lecture) | `CMD_CUE` | `MidiNote [ch].[note_on] [velocity_on]` |
| Flash **relâché** (séquence off) | autre chose | `MidiNote [ch].[note_off] [velocity_off]` |

La séquence strobes n’est pas modifiée : pas de CMD de cue, pas d’Off Cue.

Le MIDI part **uniquement à l’appui et au relâchement**, pas pendant que tu maintiens.

### Prérequis

1. **MIDI Out** dans onPC : Setup → MIDI → port de sortie (IAC / loopMIDI / interface).
2. Resolume Arena (ou autre) à l’écoute de ce port.
3. Un moniteur MIDI pour vérifier les notes pendant le mapping.

### Installation

1. Ouvre le pool **Plugins** dans grandMA2.
2. Crée un nouveau plugin (ou édite un slot vide).
3. Colle le contenu de [`midi_off_on_flash.lua`](midi_off_on_flash.lua), ou importe le fichier.
4. **Modifie la table `CONFIG`** en tête du script (voir ci-dessous).
5. Store le plugin.

### Modifier les paramètres (table `CONFIG`)

Tout se passe **en haut** de `midi_off_on_flash.lua`.

```lua
local CONFIG = {
  poll_interval = 0.03,
  debug = false,
  mappings = {
    { executor = "1.201", midi_channel = 1, note_on = 36, note_off = 37 },
  },
}
```

#### `poll_interval`

| Valeur | Effet |
| --- | --- |
| `0.03` (défaut) | Flash réactif, charge légère |
| `0.05` | Un peu plus de latence, plus léger |
| `0.02` | Le plus serré avec la vidéo, un peu plus gourmand |

#### `debug`

`true` = feedback jaune dans la cmdline à chaque appui / relâche. Pratique le temps de mapper Resolume, puis à remettre à `false`.

#### `mappings`

```lua
{ executor = "1.201", midi_channel = 1, note_on = 36, note_off = 37 },
```

| Paramètre | Obligatoire | Plage | Rôle |
| --- | --- | --- | --- |
| `executor` | oui | `"page.exec"` | Exécuteur Flash à surveiller (`"1.201"` ou `"Executor 1.201"`) |
| `midi_channel` | oui | `1`–`16` | Canal MIDI de sortie |
| `note_on` | oui | `0`–`127` | Note envoyée **à l’appui** (Note On) |
| `velocity_on` | non | `0`–`127` | Vélocité d’appui (défaut `127`) |
| `note_off` | oui | `0`–`127` | Note envoyée **au relâchement** (peut être différente de `note_on`) |
| `velocity_off` | non | `0`–`127` | Vélocité au relâchement (défaut `0` = Note Off MIDI) |

Commandes envoyées :

```text
MidiNote [midi_channel].[note_on]  [velocity_on]    // appui
MidiNote [midi_channel].[note_off] [velocity_off]   // relâchement
```

Exemple : appui → `MidiNote 1.36 127` — relâchement → `MidiNote 1.37 0`

#### Exemples

**Un Flash strobes → clip Resolume (deux notes distinctes)**

```lua
mappings = {
  { executor = "1.201", midi_channel = 1, note_on = 36, note_off = 37 },
},
```

**Même note, mode Gate / Hold dans Resolume**

```lua
mappings = {
  { executor = "1.201", midi_channel = 1, note_on = 36, note_off = 36 },
},
```

**Relâchement = autre Note On (stop Resolume mappé en Note On, pas en Note Off)**

```lua
mappings = {
  {
    executor = "1.201",
    midi_channel = 1,
    note_on = 36,
    velocity_on = 127,
    note_off = 37,
    velocity_off = 127,
  },
},
```

**Plusieurs Flash**

```lua
mappings = {
  { executor = "1.201", midi_channel = 1, note_on = 36, note_off = 37 },
  { executor = "1.202", midi_channel = 1, note_on = 38, note_off = 39 },
},
```

**Désactiver une ligne** : `--` devant la ligne.

Table vide = le plugin s’arrête tout de suite (`CONFIG.mappings is empty`).

Après toute modification de `CONFIG` : **store**, puis **relance** (Off puis Call).

### Resolume Arena

1. Sortie MIDI grandMA2 → même port que l’entrée MIDI Resolume (IAC Bus sur macOS, loopMIDI sous Windows).
2. Active le MIDI dans Resolume.
3. **Deux notes différentes** (l’idée de ce plugin) :
   - `note_on` (Note On) → **Trigger** / lecture du clip.
   - `note_off` (Note Off, ou Note On si `velocity_off = 127`) → **stop** (clip off, stop layer, ou clip noir).
4. **Même note, Gate / Hold** : `note_off = note_on` et `velocity_off = 0`. Resolume voit Note On à l’appui et Note Off au relâchement.

### Usage

| Action | Comment |
| --- | --- |
| Démarrer | Call / clic sur le plugin |
| Arrêter | **Off Plugin** (cleanup) — obligatoire pour stopper la boucle |

Mets le plugin On au démarrage du show (ou Call après le load). Flash tes strobes comme d’habitude.

Messages utiles :

- `midi_off_on_flash: started (...)` — boucle active
- `midi_off_on_flash: stopped` — boucle arrêtée
- `invalid mapping` — `executor` / note / canal incorrect
- `already On at start` — le Flash était déjà maintenu au lancement ; le premier MIDI sera le **relâchement**

### Limites (grandMA2)

- La détection utilise l’état de **playback** (`Executor x.y Cue` → classe `CMD_CUE`). L’exécuteur doit jouer une séquence (Flash normal sur un cue stocké). Un exécuteur vide ne déclenchera rien.
- Toggle / Go apparaissent aussi « on » tant que la séquence joue. Ce plugin est prévu pour des touches **Flash** (ou Temp) qui s’éteignent au relâchement.
- Pas de SysEx via la cmdline GMA2 (Notes / ControlChange / ProgramChange uniquement).
- Le poll ajoute quelques dizaines de millisecondes (`poll_interval`). Suffisant pour un clip, pas pour du MIDI audio-rate.
