# Threats: room enemies, PC viruses, apparitions

Read before touching the room threats (Jester, HaloMan, Ghosty, torch), the PC viruses, the apparitions or the scenes they use.

Moved here from CLAUDE.md on 2026-10-22, word for word (CLAUDE.md now keeps only a one-line map).

## Files

### `scenes/corridor.tscn`

STARTER right-side corridor (M4): plain box geometry + door
Marker3Ds in group "enemy_spots", kept DARK (no lights at all since
2026-10-23: the torch lights it). Instanced inside main.tscn (node
"Corridor"); move/refine/replace in editor.
2026-10-23: rebuilt straight and 6.5 m long. Three spots: SpotL1 (left,
lz -2.3), SpotR1 (right, lz -3.3), SpotL2 (left, lz -4.5; it was called
SpotR2 but was always on the left). Details in CORE.md
(`scenes/corridor.tscn`). Enemies are not resized
(owner: placeholders, they must be deformed).

### `scenes/window_left.tscn`

PLACEHOLDER window on the LEFT wall (M4, 2026-10-19, owner: "un
place holder, poi quando bisognera' sistemare la grafica 3d si
sistemera'"): plain boxes (frame, cross bars, sill), a transparent
glass quad, a weak cold SpotLight3D "LuceLuna", and OUTSIDE a dark
ground ("Terreno", at floor height) and a far UNSHADED night sky
("Notte"). THE WALL IS CUT: wallLeft in main.tscn is a CSGBox3D (it
was a MeshInstance3D with the same 7x2x0.5 box) whose child
"BucoFinestra" (operation = subtraction) removes the opening - move
the window, move the hole. "SpotFinestra" (the FEET of whoever peeks,
outside on the ground) is in "enemy_spots" AND "spot_left": Jester
and HaloMan peek from here like from the corridor doors, and the
zone to light is the left. Instanced in main.tscn as node
"WindowLeft" at (-1.6, 1.35, -0.75), rotated so its +Z faces into
the room: that is where the camera looks at pos_left (70 deg; the right
side, pos_right, is -90 since 2026-10-23, read from the variable by
_facing_zone, arrows and tests). Each
node carries an editor_description. Look at it with
tests/finestra_check.tscn.

### `scenes/enemies/jester.tscn`

Jester prefab (M4): the (downloaded) Slender model + base PBR
material (NO own light - only the torch reveals it); root runs
scripts/threats/jester.gd. The model is a PLACEHOLDER: the owner's
own model and animations replace the "Model" child, LAST, after
the gameplay (owner, 2026-10-19).

### `scenes/enemies/halo_man.tscn`

HaloMan prefab (M4, 2026-10-19): PLACEHOLDER - a dark capsule body,
a head and a glowing HALO (emissive torus) with its own OmniLight
"LuceAureola" that halo_man.gd makes pulse: unlike the Jester he
is visible in the dark, his light shows on the corridor walls.

### `scenes/enemies/ghosty.tscn`

Ghosty prefab (M4, 2026-10-19, working name): PLACEHOLDER - a pale
translucent capsule with a head and two dark eyes on its -Z (the
side look_at turns toward the player); ghosty.gd floats it.

### `scripts/threats/threat_director.gd`

ThreatDirector (M4): the room-threat director, rebuilt 2026-10-19
on the owner's design. Runs always (even inside the PC). THREE
enemies: JESTER and HALOMAN share ONE peek slot (never together):
GRACE -> WAIT -> PEEK (reaction window) -> CALM (a guaranteed safe
CALM_TIME 8 s); spots = "enemy_spots" (the three corridor doors + the
window), never the same twice in a row, zone "left" if also in
"spot_left". _scegli_chi: HaloMan only with the PC ON, HALO_PROB
0.4 (halved right after one of his).
PACING REWORK (owner, 2026-11-26: "I look around, go into the PC and
the enemy pops up"; Jester and HaloMan "work very badly"). History, so
it does not come back: peeks used to come from a "heat" (_heat, fed by
time in the PC and decaying, _update_heat, HEAT_RISE_PC, HEAT_DECAY,
INTERVAL_CALM/HOT, _interval(), a random "peek in ~N s", CALM_TIME 25 s):
a random clock that ignored where you looked, so the enemy came the
moment you turned away. Now each side has a PRESSURE,
`_pressione := {"right", "left"}` 0..1, moved by _avanza_pressioni(delta)
in every state but GRACE: a side FACED from the room (not is_in_pc() and
_facing_zone(zona)) DRAINS - delta / SCARICA_TORCIA 5 s with the torch
on, delta / SCARICA_SGUARDO 30 s by eye alone; otherwise it FILLS by
delta * _moltiplicatore() / RIEMPI (60 s at difficulty 0), except the
side of the peek in progress. WAIT peeks when _lato_pieno() finds a side
at 1.0 -> _peek("", zona); _choose_spot(zona) keeps the spots of that
side (_zone_of; all spots if it has none; still never the same twice).
_to_calm() zeroes _pressione[_peek_zone]. F11 off resets both.
So: watching a side keeps it quiet, the enemy comes from the side you
have NOT looked at (inside the PC counts as not looking).
DIFFICULTY: _moltiplicatore() = (1 + PESO_TEMPO 0.25 * clamp(tempo_partita /
RAMPA_TEMPO 900)) * (1 + PER_CHIAVE 0.2 * max(0, keys found - 1));
_difficolta() = (m-1)/(M_MAX-1) in 0..1, M_MAX = 1.25 * 1.6; it replaces
heat in REACT_CALM/HOT, HALO_REACT_CALM/HOT, GHOSTY_DURATA_CALM/HOT and
the tell intensity.
UNLOCK: _sbloccati() = GameManager.chiavi_trovate not empty. Before the
first key only the JESTER exists: _scegli_chi returns jester while
locked, _avanza_ghosty does not count _g_timer down (Ghosty comes
GHOSTY_PRIMO 45-70 s AFTER the first key), and virus_director._scegli
skips "mortale" (nuisances, YouAreStupid and the blue screen are
unchanged). Debug forza_affaccio / ghosty_forza bypass the lock;
stato_debug prints the two pressures, "(HaloMan and Ghosty locked until
the first key)" and "speed xM (difficulty D)". JESTER: dark, only the torch
shows him; repel by HOLDING the light on his zone for
USCITA_MIN..MAX 1-2 s, drawn anew each peek (_uscita_serve) - he
visibly slides back (NemicoAffaccio.ritira); the reaction clock is
frozen while lit; let go early and he comes back out at RIENTRO
0.5x and the clock runs again; REACT 8 -> 4 s. HALOMAN: lighting
him KILLS - torch on while facing his zone = game_over("halo") on
the spot (owner, 2026-10-19: his halo shows him in the dark so you
can tell him from the Jester BEFORE switching the torch on);
LOOKING BACK at him kills too - once seen (_halo_visto 1), turning
away (2) and facing his zone again = game_over("halo") (owner,
2026-11-25: it used to do nothing);
switching the PC OFF (case button or Start > Shut down) sends him
away; HALO_REACT 12 -> 8 s, because you must leave
the PC, turn to the centre and click the case. GHOSTY: his own
clock in parallel - first after GHOSTY_PRIMO 45-70 s, back
GHOSTY_PAUSA 25-45 s after being sent away; _g_p 0..1 grows while
you are NOT looking back (inside the PC counts as not looking) and
GHOSTY_GUARDATO 2x FASTER while you look at him without the torch
(owner, 2026-11-25: he used to freeze when watched), GHOSTY_DURATA 60 -> 40 s from start to strike; he is in
the room from GHOSTY_VISIBILE 0.15, walking the straight line
between the Marker3Ds "ghosty_lontano" and "ghosty_vicino" in
main.tscn; looking back FREEZES him; the torch ON while facing
back makes him vanish at once; he never strikes during a peek or
the lethal PC virus - he waits at GHOSTY_TRATTIENE 0.97 (two lethal
threats in the same instant are a lottery). Causes "jester",
"halo", "ghosty". THE TORCH is HELD now, no longer a 2 s flash
(owner: "la torcia non si comanda quanto tempo deve rimanere
accesa"): player.gd calls torch_accendi on press (looking
left/right/back, near the centre of the screen) and torch_spegni
on release; BATTERY_DRAIN 24/s while lit (~4 s; was 12/s, ~8 s, halved by the owner
2026-11-25), RECHARGE 6/s
while off, empty -> off and no relight under BATTERIA_RIACCENDE
15, flickers under 20; the beam follows the camera every frame
(_punta_torcia: from the hand, 0.2 right / 0.05 below the eye, aimed
at a point 3 m ahead and 0.2 m ABOVE the eye - except facing the
corridor (_facing_zone("right")), where it aims 6 m ahead at eye height,
and behind ("back"), where it aims straight along the camera's view, 4 m
ahead - the centre of the screen, where Ghosty comes (owner: "centrami la
torcia di dietro": it lit the painting above the bed);
2026-10-23, owner "sistema la luce della torcia per la finestra": it used
to aim 8 m ahead and 0.2 m below, so at the window, 1.6 m away, the beam
landed on the radiator; then, aimed up everywhere, it lit the corridor's
ceiling ("sembra ora che punti al soffitto").
The window glass is near-black (scenes/window_left.tscn m_vetro) so the
beam no longer turns it into a milky disc over the Jester, and the lawn
and the firs outside take the light). TELLS inside the PC: a peek (either enemy) =
the glitch.gdshader pulse, which does not say WHO (go and look);
Ghosty = a different, LIGHT tell - the screen edges cool and darken
as he closes in (inline shader, forza_velo_ghosty, from
GHOSTY_TELL_DA 0.35). solo_annota_morte (tests only) records the
cause in "morte" instead of calling game_over. Debug: forza_affaccio
(chi), allontana, ghosty_forza, ghosty_allontana, stato_debug.
Test: minacce_stanza_test.tscn.

### `scripts/threats/virus_director.gd`

VirusDirector (M5, 2026-10-18): the PC-threat director, twin of
the ThreatDirector, spawned next to it by player._spawn_threats
(it holds `player` and `os`). Three viruses, ONE AT A TIME:
"mortale" (VirusMortale), "stupido" (VirusStupido), "crash"
(OSDesktop.schermo_blu). Pacing chosen by the owner ("rari", not
too invasive): time counts only with the PC ON and LOGGED IN;
first virus after PRIMO_VIRUS 180 s, then one every PAUSA_MIN..
PAUSA_MAX 120-240 s, never the same twice in a row (PESI
0.4/0.3/0.3). One starts ONLY with the player inside the PC for
ENTRATA_MIN 4 s (they must see it begin - _in_pc_da counts only
inside, so it also means "is inside") and the desktop free
(OSDesktop.pronto_per_virus: no login, boot, dialog - the secret
folder included - or rename), and never while the Jester is
peeking (ThreatDirector.in_agguato); the ThreatDirector in turn
does not peek during the lethal virus (its `virus` ref): two lethal
threats at once are a lottery, not tension. Powering off (Start >
Shut down OR the case button) cancels the lethal one; F8 (PC
threats off) freezes the clock and removes it - F11 is the ROOM's
switch and does not touch it; stop() on win. DEV-ONLY: F9 forces the
next virus now (mortale -> stupido -> crash), SHIFT+F9 a nuisance.
avanza(delta) is public so tests run minutes in a loop.
NUISANCES (2026-11-28, owner; they were the "false alarms" of 2026-10-18): a fourth
event, "fastidio", on its OWN clock - first after FASTIDIO_PRIMO
90-180 s of PC on, then every FASTIDIO_MIN..MAX 180-300 s ("rari",
owner's pick) - shows the "buio" Apparizione for FASTIDIO_DURATA 2-2.5 s
(owner; it was 0.3-1.2 s) and removes it; it ALWAYS starts "buio" (the
only nuisance apparition). It does not count for "never the same
twice" and does not move the real viruses, except that after one the
next real virus waits at least DOPO_FASTIDIO 15 s. Same conditions as
the viruses; never over another event. The lethal ghost has NO false
alarm any more: see it = it is real. Renamed from "falso" / FALSO_*
/ DOPO_FALSO / _prossimo_falso; azzera_attesa(fastidio) (debug panel
"no wait" buttons); NOMI_DEBUG "fastidio": "nuisance (darkness)".
Pacing numbers UNCHANGED (provisional until the owner's playtests).
Test: virus_test.tscn.

### `scripts/threats/nemico_affaccio.gd`

NemicoAffaccio (2026-10-19): the shared body of the enemies that
PEEK from a spot (Jester, HaloMan) - appear_at (slides out from
behind the jamb, facing the player), ritira(t) (0 = out on the
spot, 1 = gone behind the jamb: the director drives it while you
light the Jester), dismiss, nascondi, head_world_pos. NOT
advancing.

### `scripts/threats/jester.gd`

Jester (extends NemicoAffaccio): no logic of its own - the rules
are in the ThreatDirector.

### `scripts/threats/halo_man.gd`

HaloMan (extends NemicoAffaccio): only pulses the halo light.

### `scripts/threats/ghosty.gd`

Ghosty's body: percorso(da, a, guarda), metti_a(t) along the line,
sparisci, a slow float. How far he is comes from the director.

### `scripts/os/apparizione.gd`

Apparizione (M5, 2026-10-18, owner; reworked 2026-11-28): an APPARITION
of the curse in the PC. ONE RULE (owner, 2026-11-28, "basta spegnere
altrimenti muori"): if you see the GHOST - the child or the eyes - it is
real, switch the PC off within VirusMortale.DURATA 5 s (10 s until 2026-11-28, owner: "10 secondi sono troppi") or die. The ghost
has NO false alarms. The doubt comes from NUISANCES that do not kill
(here "buio"; outside this file the blue screen and YouAreStupid). The
player learns the rule "solo la frase di morte" (the death line is the
only teacher; owner). The ghost never turns into something else: it only
grows slowly (crescita = VirusMortale.DURATA, intensita 0..1), "more of
the same". TIPI = ["bambino", "occhi", "buio"]; FANTASMI = ["bambino",
"occhi"] (the lethal ones; PESI aligned with FANTASMI, 1.0 each for now);
scegli() picks a ghost. PICCOLE and grave() are gone. WHERE (owner:
"proviamo sopra le finestre ma preferirei come adesso, diamo un po di
difficolta"; then, 2026-11-28, owner: "fallo sopra le finestre"): the
ghost layer goes ABOVE the windows by default (GameManager.
fantasma_sopra_finestre = true; OSDesktop.sopra_finestre: above
window_layer, under taskbar, Start menu and dialogs, so Start > Shut
down stays reachable). The F12 Viruses switch "Ghost above windows:
ON/OFF" stays only to compare with the old placement, the WALLPAPER
(OSDesktop.sopra_sfondo: under icons and windows, "a little
difficulty"). Earlier the same day the default was the wallpaper: it
was flipped on the owner's word. The two GHOSTS - "bambino" (the curse SHOWS
ITSELF as a child with a noose - GDD §2b) and "occhi" are below.
THE CHILD, since 2026-11-28, is the OWNER'S OWN ASCII DRAWING (owner,
in Italian: "voglio sostituire il bambino, sono riuscito a fare una
cosa del genere ... magari la puoi modificare un po per adattarla al
tema"), stored in scripts/os/bambino_arte.gd (class_name BambinoArte,
const RIGHE: 137 rows of 96 columns, ONLY the ramp " .:-=+*#%@", so
never key-shaped text). It is a hanged figure seen from BEHIND, the
head bowed forward between the shoulders (no face visible), the rope
going up to a ring at the top. Adapted to the theme on the owner's
request: the stray background dots left by the conversion were
removed, and the HEAD was redrawn (the two black blobs split by the
rope, each with a light dot, read as a face - owner: "non mi piace
sto pezzo nero e il pallino bianco"): one round nape with dark messy
hair, lit from the top left, the rope entering from above, a bit of
neck going into the collar. The drawing keeps its OWN proportions: a
first version shortened only the legs for a "child" look, but the
arms and torso stayed adult and the owner pointed out the proportions
were wrong ("non era meglio farlo semplicemente piu' piccolo?") -
its size on screen is what makes it small. Drawing in apparizione.gd:
ALTEZZA_BAMBINO 0.56 (0.74 at first; owner: "fai il bambino piu'
piccolo, ora e' troppo grosso"; the feet reach this fraction of the
usable screen height, the rope starts at the top edge), PUNTI_ARTE 12 (the
characters are drawn at this size, then the node is scaled down; rows
are twice the character width, the proportion the drawing was made
for), INCHIOSTRO 1.4 (each character is drawn 40% bigger than its
cell so it touches its neighbours: at exact size the scaled drawing
looked grey). _prepara_bambino(area) measures it and puts the rope
near the right edge (0.80-0.86 of the width) keeping the whole
drawing on screen. The drawing is TWO nodes: the ROPE (_corda_nodo,
the rows above _riga_collo, the first row with more than 10 full
marks) and the BODY (_ascii_nodo, from _riga_collo down), each drawn
ONCE by _disegna_righe(nodo, r0, r1), char by char (draw_char at its
column). MOTION = a hanging-body pendulum, _angoli(): the rope swings
around its top at PENDOLO_W 2.3 rad/s (period ~2.7 s) with PENDOLO_A
0.012 rad, the amplitude slowly varying (0.65-1.0, a slow sine with
a random _fase per appearance) and growing with intensita (x2.8 in
the real one at the end); the body hangs from the neck point
(_colonna_collo, which moves with the rope) and follows with a lag
(RITARDO_CORPO 1.1 rad of phase, 45% of the amplitude), bending
slightly at the neck. _posa_corda(angolo), _posa_corpo(angoli),
_metti_in_posa() (every frame, from avanza); _posa_bambino() = the
rope pose. Static helpers _segni(riga) and _centro_segni(riga,
se_vuota). punto_arte(col, row) gives a drawing point on the PC
screen (the tests use it): the rope pose above the neck row, the body
pose below. REJECTED 2026-11-28 (owner: "non mi piace l'animazione di
quando si gira, sembra un'immagine piatta in 2d che rotea, mi
piacerebbe fosse piu' reale quando si muove"): the slow "turning"
(x scale 0.82-1.0 of the whole drawing, one node); it is gone, the
two-part pendulum replaced it. Black (C_BAMBINO), inside
the "Figura" CanvasGroup that fades in as a whole. Cost: setup ~2 ms,
no recomposing (only the two node transforms move per frame). History, so it does not
come back: the child used to be BUILT IN CODE (about 1000 lines in
apparizione.gd: contours per part, a stencil, distance and tone
pipeline, a fixed grid recomposed every 0.09 s, ~14 ms). The owner
(2026-10-18/19) found the first round silhouette "ridiculous", a
realistic COLOUR figure "not scary", the solid silhouette "not
perfect yet", ASCII over a pool of darkness "non mi piace", white
characters "si vede poco". The built black-ASCII boy (2026-10-19)
"pare una bambola" (looks like a doll), and on 2026-11-28 a MORE
DETAILED version (bigger, stretched neck, oriented | / - \ outline
characters from online research, a rope jerk) was "bruttissimo" and
reverted. All of that code was deleted when the owner's drawing came;
do NOT rebuild a procedural child without asking the owner. Never a
face, never graphic. The old optional res://assets/textures/virus/
bambino.png stencil is gone with it. "occhi" (two REALISTIC eyes MADE OF
CHARACTERS on the same small grid, OCCHIO_A 150 px half-width
each (110 before 2026-11-28, 66 before that), OCCHIO_B 60 (was 44),
OCCHIO_DISTANZA 205 (was 150), alpha min 0.75 (was 0.55: more
contrast); red capillaries in the white (C_VENA, _vena()), more as
intensita grows; the second pair (in the real one) is placed away
from the first: _aggiungi_occhi tries 12 spots and keeps the
farthest. The eyes use their OWN ramp RAMPA_OCCHI = " .`',:;~-=+*%#&@"
(16 levels of "full" symbols, no digits so never key-shaped), and
since 2026-11-28 ("ottimizza") their composition samples the cell
CORNERS shared by four cells: ~26 -> ~8 ms per recomposition with two
pairs (tests/ascii_check). The eyes keep ASCII_FONT / ASCII_PUNTI /
ASCII_RIGA / ASCII_PASSO; _misura_cella is now only for them.
_tono_occhio computes a real eye - upper and lower lid, a
thick lash line, a few lashes curving out, the lid crease, a
shaded sclera (darker at the corners and under the upper lid), a
DARK iris with radial fibres and a darker rim, the pupil (it
dilates in the real one) and a white highlight - in TWO TONES:
white characters where the eye is light, dark ones
(C_ASCII_SCURO) where it is dark, nothing around it. The iris
follows the cursor (guarda_test in the tests), cell by cell;
they open and blink. Two stylised "(%@@@@%)" eyes were rejected:
the owner wanted real ones). The NUISANCE: "buio" (brief, harmless,
`durata` > 0 and < SOGLIA_FALSO 3 s, removes itself; since 2026-10-19, owner: it used to
darken only the wallpaper - now the WHOLE screen goes dark: windows,
icons, taskbar, AND the Start menu and dialogs opened LATER, Shut
down included. OSDesktop.sopra_tutto puts it in its OWN CanvasLayer
(layer 5, freed with it): as a plain desktop child the Start menu and
the dialogs, which move_to_front when they open, ended up above it
and "stayed unchanged" (owner). And it FLICKERS like a DYING LIGHT
BULB (_sfarfalla, owner: the first flicker, which came back almost
normal in flashes, "non mi piace" - it read as a switch): mostly on
at its usual dimness with a barely visible tremor; now and then a
BURST of 2-3 short drops (the filament losing contact) or, one time
in four, a LONG drop almost to black that recovers slowly (the
filament cooling and reheating); then quiet. No jumps - the light
follows its target with inertia, down fast (tau 0.025 s) and up
slower - and never BRIGHTER than its usual. At most 3 drops a second
(BUIO_RAFFICA_MAX, then BUIO_PAUSA_MIN 1 s of quiet): a faster
flicker can hurt photosensitive players. The darkness grows in the
real one, up to 0.85, so Start can still be found).
History, so it does not come back. REMOVED on 2026-11-28 (owner, in
Italian: "cancellali tutti lascia solo il buio"; keep the child and the
eyes): the false alarms of the ghost (the old rule "wait and see if it
stays" no longer pleased), "sangue" (blood dripping over the windows:
wavy rim, 28 drips, redrawn once on "migliora l'effetto del sangue"
after the barcode-like bars and the round "pallini" tips), "tremito"
(the window layer shaking; desktop.gd's riavvia no longer resets
window_layer.position) and "orologio" (OSDesktop.orologio_finto:
the taskbar clock going wrong - backwards, 03:33, --:--; the function
and its calls are gone). PICCOLE and grave() went with them: no small /
grave split any more. Earlier: "scritte" (a VIRUS_SCRITTA_* phrase that
typed itself on the wallpaper like a terminal line) was REMOVED on
2026-11-27 (owner: "elimina il virus 'scritte' come virus"; constants,
_scritte/_battute/_aggiungi_scritta and VIRUS_SCRITTA_1..6 in ui.csv
are gone); "lampeggio" (the whole screen flashing red like a heartbeat)
was REMOVED, the owner did not like it at all. A version with a quiet
first phase that escalated into a red/blood second phase was rejected
(owner: "tutto un'unica fase"), and so was a "scarier" version that
blacked out the whole screen around a cursor light, renamed the
desktop icons, hung the child over the windows and flashed it
subliminally - "troppo invasivi". durata > 0 = nuisance
(self-removes), crescita > 0 = the real ghost. Nothing takes the mouse;
pulisci() puts everything back (layers).

### `scripts/os/virus_mortale.gd`

VirusMortale (M5): the LETHAL virus - now a THIN wrapper: it picks
a GHOST (Apparizione.scegli, or a given one for tests; it asserts the
type is in Apparizione.FANTASMI - a nuisance can never be lethal),
grows it for DURATA 5 s (owner: 25 was too long, then 10 "sono troppi", 2026-11-28) and then emits "scaduto" ->
game_over("virus"). Powering off in time (Start > Shut down or the
case button) saves you: the director calls pulisci(). No phases,
no red wallpaper, no "non spegnermi" (VIRUS_CURSE_MSG removed from
the CSV; the old blood / shaking code is gone, see apparizione.gd).
The ghost has no false alarms: see it = switch off (Start > Shut
down, or the case button) within DURATA or die. The death lines
DEATH_VIRUS_1..4 all say to switch off (2026-11-28: 2 "One button.
You never pressed it.", 3 "It only stays while the PC is on.", 4 "You
could have switched it off. You kept reading."; 1 unchanged). It
lives INSIDE the OS, so the 3D monitor shows it too, and does not use
glitch.gdshader (the corridor enemy's warning). Known risk, accepted
by the owner: a ghost on the wallpaper hidden behind a maximized
window may go unseen ("diamo un po di difficolta"). Since 2026-11-28
the default is ABOVE the windows (GameManager.fantasma_sopra_finestre
= true, owner "fallo sopra le finestre"), so this no longer applies
by default; the switch is kept to compare with the wallpaper.
Raise DURATA if it proves unfair.

### `scripts/os/virus_stupido.gd`

VirusStupido (M5): "YouAreStupid", NOT lethal. A burst of
PRIMA_ONDATA small OSWindows (smiley icon, three faces, "YOU ARE
STUPID" / "SEI UNO STUPIDO", black/white swapping every 0.6 s -
under 1 Hz, no strobe), QUOTA_VAGANTI of them bouncing inside the
usable area (left alone while dragged/resized/maximized:
OSWindow.occupata / is_maximized), and closing one sometimes
spawns 1-2 more - like the real "You are an idiot". Two caps make
it always END: MAX_VIVE 9 open at once, MAX_TOTALE 12 in all.
Spawns wait while the desktop is not free, and power_off closes
them all without respawns (the respawn is queued, and by then the
PC is off). It CANNOT BE IGNORED (owner, 2026-10-18): the windows
are OSWindow.blocca_in_cima() - ALWAYS ON TOP (OSDesktop._alza
re-raises them over any window that gets focus, clicked or not),
it CANNOT BE MINIMIZED: the three title-bar buttons are there
(the owner wanted them back after a version that hid min/max)
but "minimize" is DISABLED (GlyphButton.disabilitato: grey
embossed glyph, clicks do nothing) and the taskbar button does
not hide it either (a version where it minimized and popped
back after 2 s was tried and dropped by the owner) - each
new one takes the keyboard focus away (gui_release_focus), and
while any is open another arrives every INSISTENZA 5 s, within
the caps. The text stays ENGLISH in every language (it is the
virus's name, like "You are an idiot"). A moving window FREEZES
while one of its title-bar buttons is held (OSWindow.occupata ->
GlyphButton.premuto): a button fires on RELEASE only if the mouse
is still over it, so on a window sliding away the X visibly
pressed and did nothing (owner's report).
EASIER TO CLOSE (owner, 2026-11-28: "rendere un po' piu' facile
chiudere"; Fitts' law: target size drives errors more than distance,
and errors grow with a moving target's speed): the X takes a click
OSWindow.MARGINE_X_VIRUS 7 px around its drawing (GlyphButton.margine,
via _has_point; set by blocca_in_cima, the look stays Win95), speed
80-140 px/s (was 120-210), PROB_FIGLI 0.4
(was 0.55), MAX_TOTALE 12 (was 16). Tried and dropped by the owner: a
bouncer slowing down under the mouse ("meglio" without).

### `scripts/os/schermo_blu.gd`

SchermoBlu (M5): the Win95 BLUE SCREEN, text mode (mono font,
~80 columns, the system name "WHALE" in a grey box, real
exception codes and VxD names, blinking cursor). It REBOOTS THE
PC BY ITSELF after DURATA 5 s, with a countdown on the last line
("Restarting in N seconds..." / BSOD_RESTART with {N}) - owner,
2026-10-18, who did not like having to press a key. A crash is
something you SUFFER, like the unskippable boot, while the room
threats keep running. On "scaduto", OSDesktop.riavvia closes
every window, shows RIAVVIO_NERO 1.2 s of BLACK (a boot state:
no input, no virus, the case button cancels it via _boot_token),
then the BIOS POST, boot and login. Keys and clicks are EATEN
(its _input runs before the desktop's, children first) so they
do not reach the windows below - but ESC and P are decided in
the room first: ESC leaves the PC while the countdown carries on
on the 3D monitor, P pauses and the countdown freezes with the
tree. History, so it does not come back: it was "misto" (usually
only the front program closed), then "any key to restart" - which
needed a 0.7 s key delay, because the same F9 that starts it also
reached the OS and closed it in the very instant it opened ("with
F9 the blue screen never appears" - owner). No CTRL+ALT+DEL line:
the host OS takes that combination before the game ever sees it.

### `scripts/os/glitch.gdshader`

Reusable glitch (RGB split, slice-tear, scanlines, noise);
the ThreatDirector's full-screen WARNING and the death screen,
foundation for M5. NOT the secret folder any more (see below).

## Feature notes

- **PC viruses** (M5, 2026-10-18): `scripts/threats/virus_director.gd` runs three, rare
  and one at a time (first after 3 min of PC on, then every 2-4 min; only while the player
  is inside the PC): the **lethal** one (a **ghost**, `scripts/os/apparizione.gd`: the hanged
  child (detailed black ASCII characters) or two realistic eyes made of characters, on the
  above the windows by default (the wallpaper with the dev switch); it stays and grows - power
  off within 5 s - Start > Shut down or the case - or `game_over("virus")`; no false alarms,
  owner 2026-11-28 "basta spegnere altrimenti muori"). Alone every 3-5 min comes a
  **nuisance**, the screen going dark and flickering for 2-2.5 s (blood, shaking windows and the
  wrong clock were removed 2026-11-28, "cancellali tutti lascia solo il buio"), **YouAreStupid** (a burst of bouncing smiley windows that
  multiply when closed, capped so it always ends; not lethal) and the **blue screen** (after a
  5-second countdown the PC reboots by itself: black, BIOS, boot, login; every window lost). DEV-ONLY **F9** forces the next one.
  Test: `tests/virus_test.tscn`.

- **Room threats** (M4, rebuilt 2026-10-19 on the owner's design): the starter corridor
  **`scenes/corridor.tscn`** (instanced in `main.tscn`, three doors = `Marker3D`s in
  **`enemy_spots`**) and the **window** on the left wall (`scenes/window_left.tscn`, the wall
  really cut, its spot in `enemy_spots` + `spot_left`). `player.gd::_spawn_threats()` spawns
  the **ThreatDirector** (see its entry above), which runs always, even inside the PC:
  - **Jester** (`scenes/enemies/jester.tscn`, the Slender model as a placeholder): peeks from
    a door or the window, dark - only the torch shows him; **hold the torch on him** for 1-2 s
    (random each time) and he slides away; let go early and he comes back.
  - **HaloMan** (`halo_man.tscn`, placeholder with a glowing halo): same spots, never together
    with the Jester, only with the PC on; **do not light him** - the torch on him kills you, and
    so does looking back at him after turning away; **switch the PC off**.
  - **Ghosty** (`ghosty.tscn`, working name, placeholder): from **behind**; the longer you do
    not look back (or sit in the PC) the closer he gets; looking back without light makes him rush (twice as fast), the **torch**
    makes him vanish. He never strikes during a peek or the lethal PC virus.
  The **torch** is HELD (press = on, release = off) with a battery (~4 s of light; no HUD bar since 2026-11-25, owner: the flicker under 20 is the only sign). Inside
  the PC a glitch pulse warns of a peek and the screen edges cool down as Ghosty approaches. The
  room is kept dark (`player._setup_atmosphere`: low ambient, **no fog** — FNAF4-style). Deaths:
  `game_over("jester" / "halo" / "ghosty")`, each with its own subtitles
  (`DEATH_JESTER_*`, `DEATH_HALO_*`, `DEATH_GHOSTY_*`). Stopped on win. Models and animations
  are placeholders, to be replaced LAST (owner). Test: `tests/minacce_stanza_test.tscn`.
