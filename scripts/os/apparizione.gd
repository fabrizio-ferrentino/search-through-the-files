class_name Apparizione
extends Node

# Un'APPARIZIONE della maledizione dentro il PC (M5). Due usi, con UNA regola semplice
# (proprietario, 28/11/2026): se vedi il FANTASMA -- il bambino o gli occhi -- e' vero e devi
# SPEGNERE il PC entro VirusMortale.DURATA, se no muori. Il fantasma non ha falsi allarmi.
# Il dubbio lo danno i FASTIDI che non uccidono: qui il "buio" (breve, sparisce da solo), fuori
# lo schermo blu e YouAreStupid. Il fantasma cresce piano ma resta se stesso: niente fasi (il
# proprietario ha scartato la versione "prima piccola, poi sangue").
#   FANTASMI (VirusMortale): SOPRA le finestre (sopra_finestre, sotto barra, menu Avvio e
#   dialoghi: proprietario, 28/11/2026, "fallo sopra le finestre"); con
#   GameManager.fantasma_sopra_finestre spento (F12) tornano sulla carta da parati, per confronto.
#   "bambino"   la maledizione si MOSTRA (GDD §2b: l'origine e' il ragazzo, il bambino e' la
#               forma che prende): un impiccato visto di SPALLE, la testa piegata in avanti
#               fra le spalle (mai il viso), la corda che sale a un anello in alto. E' il
#               DISEGNO ASCII del proprietario (bambino_arte.gd, 28/11/2026), adattato al tema
#               (puntini sparsi tolti, gambe da bambino), disegnato con CARATTERI NERI e
#               piccoli, vicino al bordo destro; oscilla come un corpo appeso (_angoli).
#               Storia, perche' non torni: prima era una sagoma costruita in codice (forme
#               tonde "ridicole", poi colori "non fa paura", poi ASCII da poligoni: "pare una
#               bambola"; la versione "piu' dettagliata" era "bruttissima"); niente alone nero
#               dietro, caratteri NERI (bianchi "si vedeva poco"). Mai il viso, niente di macabro;
#   "occhi"     due occhi REALISTICI fatti di caratteri (palpebre, ciglia, iride, pupilla,
#               riflesso): bianchi dove l'occhio e' chiaro, scuri dove e' scuro, niente attorno;
#               l'iride segue il cursore, sbattono. (Due occhietti stilizzati "(%@@@@%)" sono
#               stati scartati: il proprietario li voleva veri.)
#   FASTIDIO (VirusDirector, con "durata"):
#   "buio"      TUTTO lo schermo si scurisce -- finestre, icone, barra, e anche il menu Avvio e
#               i dialoghi aperti DOPO, "Arresta il sistema" compreso (sopra_tutto: uno strato
#               a parte, sempre sopra; il menu e i dialoghi si portano in primo piano e prima
#               gli passavano sopra, "rimangono invariati" -- proprietario) -- e SFARFALLA come
#               una LAMPADINA CHE STA PER SPEGNERSI (proprietario, 19/10/2026: era solo la carta
#               da parati, poi un lampeggio che "non mi piace", poco naturale): vedi _sfarfalla.
#               Mai piu' di 3 cali al secondo (BUIO_RAFFICA_MAX, poi BUIO_PAUSA_MIN di quiete):
#               uno sfarfallio piu' fitto puo' far male a chi e' fotosensibile. Dura meno di
#               SOGLIA_FALSO e sparisce del tutto.
# TOLTI dal proprietario, da NON rimettere: i falsi allarmi del fantasma, "sangue", "tremito" e
# "orologio" (28/11/2026: la regola "aspetta e vedi se resta" non piaceva piu'), "scritte" (una
# frase che si digitava sullo sfondo, 27/11/2026), "lampeggio" (lo schermo rosso a lampi).
# Nessuno strato prende il mouse; pulisci() rimette tutto com'era.

signal finita

const TIPI := ["bambino", "occhi", "buio"]
const FANTASMI := ["bambino", "occhi"]   # i mortali; il resto di TIPI sono fastidi
const PESI := [1.0, 1.0]           # stesso ordine di FANTASMI
const SOGLIA_FALSO := 3.0          # un fastidio dura SEMPRE meno di questo
const BUIO_RAFFICA_MAX := 3        # buio: al massimo tanti cali in una raffica...
const BUIO_PAUSA_MIN := 1.0        # ...e poi almeno tanto di quiete: mai piu' di 3 cali al secondo
const COMPARSA := 0.25             # secondi per comparire
# --- il bambino (il disegno di bambino_arte.gd) ---
const ALTEZZA_BAMBINO := 0.56     # i piedi arrivano qui, in frazione dell'altezza utile dello schermo
                                  # (a 0.74 era "troppo grosso", proprietario 28/11/2026)
# Il movimento di un corpo APPESO (proprietario: girare schiacciando il disegno "sembra
# un'immagine piatta in 2d che rotea", lo voleva piu' "reale"): un pendolo -- oscilla in fretta e
# di pochissimo, con un'ampiezza che cambia piano, mai uguale -- e il corpo SEGUE la corda con un
# ritardo, piegando appena al collo.
const PENDOLO_W := 2.3            # rad/s: un periodo di ~2.7 s, come una corda di un metro e mezzo
const PENDOLO_A := 0.012          # radianti di oscillazione della corda (nel vero cresce)
const RITARDO_CORPO := 1.1        # di quanto il corpo resta indietro rispetto alla corda (radianti di fase)
const PUNTI_ARTE := 12            # i caratteri si disegnano a questa misura, poi il disegno si rimpicciolisce
const INCHIOSTRO := 1.4           # ogni carattere e' piu' grande della sua cella e tocca i vicini: rimpicciolito,
                                  # a misura esatta il disegno veniva grigio, sbiadito
const C_BAMBINO := Color(0.02, 0.02, 0.03)
# --- gli occhi ---
const ASCII_FONT := "mono_b"            # grassetto: il tondo, sotto il CRT, diventava un filo
const ASCII_PUNTI := 9                  # corpo del carattere: piccolo = piu' dettaglio (era 13)
const ASCII_RIGA := 9.0                 # passo verticale stretto, come l'ASCII art vera
const ASCII_PASSO := 0.09               # ogni quanto si ricompongono (a scatti: e' un terminale)
const C_ASCII := Color(1.0, 1.0, 1.0)                # gli occhi: sclera, riflesso
const C_ASCII_SCURO := Color(0.03, 0.025, 0.035)   # gli occhi: pupilla, ciglia, iride scura
# gli occhi: due occhi REALISTICI fatti di caratteri (proprietario: "preferirei degli occhi
# realistici"), sulla stessa griglia piccola del bambino. OCCHIO_A = mezza larghezza di un
# occhio (px), OCCHIO_B = mezza apertura; l'iride segue il cursore.
const OCCHIO_A := 150.0                 # a 66 px erano 5 righe, a 110 ancora poco dettaglio (28/11/2026)
const OCCHIO_B := 60.0
const OCCHIO_DISTANZA := 205.0          # dal centro della coppia al centro di un occhio
const C_VENA := Color(0.78, 0.10, 0.10)  # i capillari nel bianco: piu' fitti nel vero
# la rampa degli occhi: 16 livelli di simboli pieni, niente cifre (mai forme di chiave)
const RAMPA_OCCHI := " .`',:;~-=+*%#&@"

var tipo := ""
var durata := 0.0          # > 0: fastidio, sparisce da solo dopo questi secondi
var crescita := 0.0        # > 0: vero, l'intensita' arriva a 1 in questi secondi
var intensita := 0.0       # 0..1

var _os: OSDesktop = null
var _rng: RandomNumberGenerator = null
var _t := 0.0
var _fatta := false
var _sfondo: Control = null        # fantasmi: lo strato (sfondo o sopra le finestre)
var _velo: ColorRect = null        # buio
var _velo_strato: CanvasLayer = null   # buio: lo strato sopra tutto che lo contiene
var _luce := 1.0                   # buio: la "lampadina" (1 = al suo solito, 0 = spenta)
var _luce_meta := 1.0              # buio: dove la luce sta andando
var _luce_passo := 0.0             # buio: fra quanto cambia meta
var _tau_su := 0.05                # buio: quanto ci mette a riprendersi (il filamento si riscalda)
var _cali: Array = []              # buio: i prossimi passi della raffica, [meta, durata, tau_su]
var _in_raffica := false
var _occhi: Array = []             # [centro della coppia, fase del battito, nato a (s)]
var _celle_occhi: Array = []       # [posizione, carattere, colore], ricomposte ogni ASCII_PASSO
var guarda_test: Variant = null    # SOLO i test: il punto che gli occhi guardano (se no il mouse)
var _bambino := Vector2.ZERO       # bambino: dove la corda tocca il bordo alto dello schermo
var _gruppo: CanvasGroup = null    # bambino: la figura si sfuma IN BLOCCO (vedi setup)
var _ascii_nodo: Node2D = null     # bambino: il CORPO (dalla riga del collo in giu')
var _corda_nodo: Node2D = null     # bambino: la CORDA (le righe sopra il collo)
var _riga_collo := 0               # bambino: la prima riga del corpo (dove la corda arriva alla testa)
var _colonna_collo := 0.0          # bambino: dove la corda arriva al collo
var _fase := 0.0                   # bambino: per non oscillare tutti uguali
var _scala_arte := 1.0             # bambino: quanto si rimpicciolisce il disegno
var _largo_arte := 0.0             # bambino: un carattere a PUNTI_ARTE (le righe sono il doppio)
var _colonna_corda := 0.0          # bambino: la colonna della corda nella prima riga del disegno
var _cella := Vector2.ZERO
var _ascii_t := 0.0

# Un fantasma a caso secondo i PESI.
static func scegli(rng: RandomNumberGenerator) -> String:
	var tot := 0.0
	for p in PESI:
		tot += float(p)
	var x := rng.randf() * tot
	for i in range(FANTASMI.size()):
		x -= float(PESI[i])
		if x <= 0.0:
			return FANTASMI[i]
	return FANTASMI[FANTASMI.size() - 1]

func setup(os: OSDesktop, che_tipo: String, rng: RandomNumberGenerator) -> void:
	_os = os
	_rng = rng
	tipo = che_tipo
	name = "Apparizione"
	var area := Vector2(os.size.x, os.size.y - OSDesktop.TASKBAR_H)
	match tipo:
		"buio":
			_velo = ColorRect.new()
			_velo.name = "Apparizione_buio"
			_velo.color = Color(0, 0, 0, 0)
			_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_velo_strato = os.sopra_tutto(_velo)
			_luce_passo = _rng.randf_range(0.3, 1.0)
			_velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		"bambino", "occhi":
			_sfondo = Control.new()
			_sfondo.name = "Apparizione_" + tipo
			_sfondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_sfondo.draw.connect(_disegna_sfondo)
			if GameManager.fantasma_sopra_finestre:
				os.sopra_finestre(_sfondo)
			else:
				os.sopra_sfondo(_sfondo)
			_sfondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			if tipo == "bambino":
				# Un CanvasGroup: la figura si disegna OPACA e il gruppo la sfuma tutta insieme
				_gruppo = CanvasGroup.new()
				_gruppo.name = "Figura"       # non "Apparizione*": i test contano quelli
				_gruppo.self_modulate.a = 0.0
				_sfondo.add_child(_gruppo)
				_corda_nodo = Node2D.new()
				_corda_nodo.name = "Corda"
				_gruppo.add_child(_corda_nodo)
				_ascii_nodo = Node2D.new()
				_ascii_nodo.name = "Disegno"
				_gruppo.add_child(_ascii_nodo)
				_prepara_bambino(area)
			else:
				_sfondo.modulate.a = 0.0
				_aggiungi_occhi()
				_componi_occhi()

# Quanto e' "comparsa" adesso (0..1).
func comparsa() -> float:
	return smoothstep(0.0, COMPARSA, _t)

func attiva() -> bool:
	return not _fatta

func _process(delta: float) -> void:
	avanza(delta)

# Il passo, pubblico perche' i test (e VirusMortale) lo fanno girare a mano.
func avanza(delta: float) -> void:
	if _fatta:
		return
	_t += delta
	if crescita > 0.0:
		intensita = clampf(_t / crescita, 0.0, 1.0)
	if durata > 0.0 and _t >= durata:
		pulisci()
		return
	match tipo:
		"buio":
			_sfarfalla(delta)
		"bambino":
			# quasi piena da subito, piena nel vero
			_gruppo.self_modulate.a = clampf(0.85 * comparsa() + 0.15 * intensita, 0.0, 1.0)
			_metti_in_posa()
		"occhi":
			if intensita > 0.5 and _occhi.size() < 2:
				_aggiungi_occhi()
			_sfondo.modulate.a = clampf(0.85 * comparsa() + 0.15 * intensita, 0.0, 1.0)
			_ascii_t -= delta
			if _ascii_t <= 0.0:
				_ascii_t = ASCII_PASSO
				_componi_occhi()

# --- il buio ---

# Il buio: lo scuro (che con una crescita arriverebbe a 0.85: Avvio deve restare trovabile) e la luce
# sfarfalla come una LAMPADINA CHE STA PER SPEGNERSI (proprietario: "piu' naturale"). Quasi
# sempre accesa al suo solito, con un tremolio appena; ogni tanto una RAFFICA di 2-3 cali brevi
# (il filamento che perde contatto) oppure un calo LUNGO quasi al buio che si riprende piano
# (il filamento che si raffredda e si riscalda); poi quiete. Niente scatti: la luce va verso la
# meta con un'inerzia, scende in fretta e risale piu' lenta. Mai PIU' CHIARA del suo solito: la
# prima versione tornava quasi normale a lampi, e sembrava un interruttore, non una lampadina.
# Lo sfarfallio parte dopo la comparsa, quando e' gia' buio.
func _sfarfalla(delta: float) -> void:
	var scuro: float = clampf(0.62 * comparsa() + 0.23 * intensita, 0.0, 0.85)
	if _t >= COMPARSA + 0.1:
		_luce_passo -= delta
		if _luce_passo <= 0.0:
			if not _cali.is_empty():
				var c: Array = _cali.pop_front()
				_luce_meta = c[0]
				_luce_passo = c[1]
				_tau_su = c[2]
			elif _in_raffica:
				_in_raffica = false                    # quiete: torna al suo solito
				_luce_meta = 1.0
				_luce_passo = _rng.randf_range(BUIO_PAUSA_MIN, 2.6)
			else:
				_prepara_raffica()
				_luce_passo = 0.0
	# discesa 30 ms: a 25 un calo fino al buio poteva saltare >0.25 di alfa in 1/30 s (BUIO_LAMPADINA)
	var tau: float = 0.03 if _luce_meta < _luce else _tau_su
	_luce = lerpf(_luce, _luce_meta, 1.0 - exp(-delta / tau))
	var tremolio: float = 1.0 - 0.02 * absf(sin(_t * 23.0) * sin(_t * 7.3))   # mai ferma, mai piu' chiara
	_velo.color.a = clampf(1.0 - (1.0 - scuro) * _luce * tremolio, 0.0, 0.96)

# Una raffica: 2-3 cali brevi con un mezzo ritorno fra l'uno e l'altro, oppure (una volta su
# quattro) un calo lungo quasi al buio che si riprende lento.
func _prepara_raffica() -> void:
	_in_raffica = true
	_cali.clear()
	if _rng.randf() < 0.25:
		_cali.append([_rng.randf_range(0.03, 0.12), _rng.randf_range(0.25, 0.6), 0.35])
		return
	var n := _rng.randi_range(2, BUIO_RAFFICA_MAX)
	for i in range(n):
		_cali.append([_rng.randf_range(0.15, 0.5), _rng.randf_range(0.04, 0.09), 0.05])
		if i < n - 1:
			_cali.append([_rng.randf_range(0.8, 1.0), _rng.randf_range(0.06, 0.16), 0.05])

# Una coppia di occhi; la seconda (nel vero) non deve accavallarsi alla prima: si prova
# qualche posto e si tiene il piu' lontano.
func _aggiungi_occhi() -> void:
	var area := Vector2(_os.size.x, _os.size.y - OSDesktop.TASKBAR_H)
	var meglio := Vector2.ZERO
	var dist_meglio := -1.0
	for _prova in range(12):
		var c := Vector2(_rng.randf_range(0.38, 0.70) * area.x, _rng.randf_range(0.20, 0.75) * area.y)
		var d := INF
		for o in _occhi:
			var dd: Vector2 = (c - (o[0] as Vector2)).abs()
			# distanza "in occhi": orizzontale rispetto alla larghezza della coppia, verticale all'altezza
			d = minf(d, maxf(dd.x / (OCCHIO_DISTANZA * 2.0 + OCCHIO_A * 2.2), dd.y / (OCCHIO_A * 1.4)))
		if d > dist_meglio:
			dist_meglio = d
			meglio = c
		if d >= 1.0:
			break
	_occhi.append([meglio, _rng.randf_range(0.0, 5.0), _t])

func _disegna_sfondo() -> void:
	if _sfondo == null or tipo != "occhi":
		return
	var f := Win95.font(ASCII_FONT)
	for k in _celle_occhi:
		_sfondo.draw_char(f, k[0], k[1], ASCII_PUNTI, k[2])

# --- il bambino ---

# Le misure del disegno, una volta sola: alto ALTEZZA_BAMBINO dello schermo con la corda che
# parte dal bordo alto, vicino al bordo destro (a sinistra ci sono le icone del desktop) ma
# tutto dentro. Le righe sono alte il DOPPIO di un carattere: e' la proporzione per cui il
# disegno e' stato fatto.
func _prepara_bambino(area: Vector2) -> void:
	_largo_arte = Win95.font(ASCII_FONT).get_char_size(ord("M"), PUNTI_ARTE).x
	var righe: Array = BambinoArte.RIGHE
	var colonne := 0
	for r in righe:
		colonne = maxi(colonne, (r as String).length())
	_scala_arte = area.y * ALTEZZA_BAMBINO / (righe.size() * _largo_arte * 2.0)
	# la corda: il centro dei segni della prima riga (l'anello)
	var prima: String = righe[0]
	var somma := 0.0
	var n := 0
	for c in range(prima.length()):
		if prima[c] != " " and prima[c] != ".":
			somma += c
			n += 1
	_colonna_corda = somma / maxf(1.0, float(n)) + 0.5
	# il collo: la prima riga larga (la corda e' sottile, la testa china no), e la corda subito sopra
	_riga_collo = 1
	for i in range(1, righe.size()):
		if _segni(righe[i]) > 10:
			_riga_collo = i
			break
	_colonna_collo = _centro_segni(righe[_riga_collo - 1], _colonna_corda)
	var x: float = area.x * _rng.randf_range(0.80, 0.86)
	x = minf(x, area.x - 12.0 - (colonne - _colonna_corda) * _largo_arte * _scala_arte)
	x = maxf(x, _colonna_corda * _largo_arte * _scala_arte + 12.0)
	_bambino = Vector2(x, 0.0)
	_fase = _rng.randf_range(0.0, TAU)
	_corda_nodo.draw.connect(_disegna_righe.bind(_corda_nodo, 0, _riga_collo))
	_ascii_nodo.draw.connect(_disegna_righe.bind(_ascii_nodo, _riga_collo, righe.size()))
	_metti_in_posa()
	_corda_nodo.queue_redraw()
	_ascii_nodo.queue_redraw()

# Quanti segni "pieni" ha una riga del disegno, e dove sta il loro centro.
static func _segni(riga: String) -> int:
	var n := 0
	for c in range(riga.length()):
		if riga[c] != " " and riga[c] != ".":
			n += 1
	return n

static func _centro_segni(riga: String, se_vuota: float) -> float:
	var somma := 0.0
	var n := 0
	for c in range(riga.length()):
		if riga[c] != " " and riga[c] != ".":
			somma += c
			n += 1
	return somma / n + 0.5 if n > 0 else se_vuota

# Gli angoli di adesso: la corda oscilla attorno al suo punto in alto, il corpo segue in ritardo.
func _angoli() -> Vector2:
	var ampiezza: float = PENDOLO_A * (1.0 + 1.8 * intensita) * (0.65 + 0.35 * sin(_t * 0.21 + _fase))
	var corda: float = ampiezza * sin(_t * PENDOLO_W + _fase)
	var corpo: float = corda + 0.45 * ampiezza * sin(_t * PENDOLO_W + _fase - RITARDO_CORPO)
	return Vector2(corda, corpo)

# La posa della CORDA: ruota attorno al punto in alto. Da sola fa da posa del bambino per chi
# chiede "dove sta" (i test usano punto_arte).
func _posa_bambino() -> Transform2D:
	return _posa_corda(_angoli().x)

func _posa_corda(angolo: float) -> Transform2D:
	return Transform2D(angolo, _bambino) * Transform2D(0.0, Vector2(_scala_arte, _scala_arte), 0.0, Vector2.ZERO) \
			* Transform2D(0.0, Vector2(-_colonna_corda * _largo_arte, 0.0))

# La posa del CORPO: appeso al collo (che si muove con la corda), con il suo angolo.
func _posa_corpo(a: Vector2) -> Transform2D:
	var collo_arte := Vector2(_colonna_collo * _largo_arte, _riga_collo * _largo_arte * 2.0)
	var collo: Vector2 = _posa_corda(a.x) * collo_arte
	return Transform2D(a.y, collo) * Transform2D(0.0, Vector2(_scala_arte, _scala_arte), 0.0, Vector2.ZERO) \
			* Transform2D(0.0, -collo_arte)

func _metti_in_posa() -> void:
	var a := _angoli()
	_corda_nodo.transform = _posa_corda(a.x)
	_ascii_nodo.transform = _posa_corpo(a)

# Un punto del disegno (colonna, riga) sullo schermo del PC, nella posa di adesso (i test).
func punto_arte(colonna: float, riga: float) -> Vector2:
	var a := _angoli()
	var t: Transform2D = _posa_corda(a.x) if riga < _riga_collo else _posa_corpo(a)
	return t * Vector2(colonna * _largo_arte, riga * _largo_arte * 2.0)

# Le righe r0..r1 del disegno, carattere per carattere alla sua colonna (non draw_string: i
# caratteri sono piu' grandi della cella, INCHIOSTRO, e il passo deve restare quello del
# disegno). Si disegnano una volta sola: dopo si muovono solo i nodi.
func _disegna_righe(nodo: Node2D, r0: int, r1: int) -> void:
	var f := Win95.font(ASCII_FONT)
	var punti := roundi(PUNTI_ARTE * INCHIOSTRO)
	var su := f.get_ascent(punti)
	var sposta: float = (f.get_char_size(ord("M"), punti).x - _largo_arte) * 0.5   # centrato nella cella
	var righe: Array = BambinoArte.RIGHE
	for i in range(r0, r1):
		var riga: String = righe[i]
		var y: float = i * _largo_arte * 2.0 + _largo_arte + su * 0.25
		for c in range(riga.length()):
			var ch := riga.unicode_at(c)
			if ch != 32:
				nodo.draw_char(f, Vector2(c * _largo_arte - sposta, y), String.chr(ch), punti, C_BAMBINO)

# Gli OCCHI: per ogni cella della griglia (la stessa, piccola, del bambino) il tono di un
# occhio vero, calcolato (_tono_occhio), con 4 campioni -> un carattere della rampa: BIANCO
# dove il tono e' positivo (la sclera, il riflesso), SCURO dove e' negativo (pupilla, bordo
# dell'iride, ciglia). Il nero sta solo DENTRO l'occhio: attorno niente alone.
func _componi_occhi() -> void:
	if _sfondo == null:
		return
	var cella := _misura_cella()
	var f := Win95.font(ASCII_FONT)
	var alza: float = (cella.y + f.get_ascent(ASCII_PUNTI) - f.get_descent(ASCII_PUNTI)) * 0.5
	var guarda: Vector2 = guarda_test if guarda_test != null else _sfondo.get_local_mouse_position()
	var n_rampa := RAMPA_OCCHI.length()
	_celle_occhi.clear()
	for o in _occhi:
		var coppia: Vector2 = o[0]
		var eta: float = _t - float(o[2])
		# si aprono, e ogni tanto sbattono (la palpebra scende e risale in ~0.2 s)
		var aperto: float = smoothstep(0.0, 0.3, eta)
		var b: float = fmod(_t + float(o[1]), 4.7)
		if b < 0.2:
			aperto = minf(aperto, absf(b - 0.1) / 0.1)
		for lato in [-1.0, 1.0]:
			var centro: Vector2 = coppia + Vector2(lato * OCCHIO_DISTANZA, 0.0)
			# l'iride va verso il punto guardato, ma resta nell'occhio
			var verso: Vector2 = guarda - centro
			var iride := Vector2(clampf(verso.x / 420.0, -1.0, 1.0) * 0.30,
					clampf(verso.y / 420.0, -1.0, 1.0) * 0.10)
			var c0 := int(floor((centro.x - OCCHIO_A * 1.1) / cella.x))
			var c1 := int(ceil((centro.x + OCCHIO_A * 1.1) / cella.x))
			var r0 := int(floor((centro.y - OCCHIO_A * 0.78) / cella.y))
			var r1 := int(ceil((centro.y + OCCHIO_A * 0.55) / cella.y))
			# i campioni sugli ANGOLI delle celle, condivisi fra quattro celle (~4 volte meno conti)
			var ir := Vector2(iride.x * lato, iride.y)
			var w1 := c1 - c0 + 1
			var ang := PackedFloat32Array()
			ang.resize(w1 * (r1 - r0 + 1))
			for rr in range(r0, r1 + 1):
				for cc in range(c0, c1 + 1):
					var q: Vector2 = (Vector2(cc * cella.x, rr * cella.y) - centro) / OCCHIO_A
					ang[(rr - r0) * w1 + cc - c0] = _tono_occhio(Vector2(q.x * lato, q.y), ir, aperto, lato)
			for r in range(r0, r1):
				for c in range(c0, c1):
					var p := Vector2((c + 0.5) * cella.x, (r + 0.5) * cella.y)
					var k := (r - r0) * w1 + c - c0
					var tono: float = (ang[k] + ang[k + 1] + ang[k + w1] + ang[k + w1 + 1]) * 0.25
					if absf(tono) < 0.08:
						continue
					var i := clampi(roundi(absf(tono) * (n_rampa - 1)), 1, n_rampa - 1)
					var col := C_ASCII if tono > 0.0 else C_ASCII_SCURO
					if tono > 0.0 and tono < 0.97:
						var qc: Vector2 = (p - centro) / OCCHIO_A
						if _vena(Vector2(qc.x * lato, qc.y), Vector2(iride.x * lato, iride.y), lato):
							col = C_VENA
					_celle_occhi.append([Vector2(c * cella.x, r * cella.y + alza), RAMPA_OCCHI[i],
							Color(col, lerpf(0.75, 1.0, absf(tono)))])
	_sfondo.queue_redraw()

# Il tono di un occhio nel punto q (unita' = mezza larghezza; x verso l'ESTERNO dell'occhio,
# cosi' i due occhi sono speculari): + bianco, - scuro, 0 niente (la carta da parati).
func _tono_occhio(q: Vector2, iride: Vector2, aperto: float, lato: float) -> float:
	var u := q.x
	var v := q.y
	if absf(u) > 1.08:
		return 0.0
	var k := OCCHIO_B / OCCHIO_A
	var w := maxf(0.0, 1.0 - u * u)
	# le palpebre: quella di sopra ha la gobba verso l'interno, l'angolo esterno un po' piu' su
	var su_aperta: float = -k * pow(w, 0.65) * (1.0 + 0.12 * u) - 0.03 * u
	var giu: float = k * 0.72 * pow(w, 0.9)
	var su: float = lerpf(giu - 0.01, su_aperta, aperto)
	var piega: float = su_aperta - 0.20 * pow(w, 0.5)
	# FUORI dall'apertura
	if v < su or v > giu or absf(u) > 1.0:
		var dsu := su - v                  # quanto sopra il bordo della palpebra
		if absf(u) <= 1.0 and dsu >= 0.0 and dsu < 0.055:
			return -0.9                    # la linea delle ciglia, spessa
		if u > -0.55 and u < 0.95 and dsu >= 0.055 and dsu < 0.17 * (1.0 - absf(u) * 0.5):
			# le ciglia: pochi tratti corti che piegano verso l'esterno (fitte facevano rumore)
			var t: float = fposmod((u - dsu * 1.2) * 7.0, 1.0)
			if t < 0.2:
				return -0.6
		if absf(u) < 0.8 and absf(v - piega) < 0.02:
			return -0.15                   # la piega della palpebra, appena
		if absf(u) < 0.9 and absf(v - giu - 0.02) < 0.025:
			return -0.3                    # il bordo di sotto
		return 0.0
	# DENTRO: sclera, iride, pupilla, riflesso
	var d := Vector2(u, v).distance_to(iride)
	var raggio := k * 1.05
	var pupilla := raggio * (0.36 + 0.18 * intensita)    # nel vero si dilata
	# il riflesso sta dalla STESSA parte dello schermo in tutti e due (una luce sola)
	var riflesso := Vector2(u, v).distance_to(iride + Vector2(-raggio * 0.35 * -lato, -raggio * 0.38))
	if riflesso < raggio * 0.17:
		return 1.0
	var ombra: float = smoothstep(su, su + 0.16, v)      # sotto la palpebra di sopra e' piu' scuro
	if d < pupilla:
		return -1.0
	if d < raggio:
		# l'iride SCURA (chiara si perdeva nella sclera): fibre a raggiera, bordo piu' scuro
		var ang := atan2(v - iride.y, u - iride.x)
		var fibre: float = sin(ang * 13.0 + sin(ang * 5.0) * 2.0) * 0.5 + 0.5
		var bordo: float = smoothstep(raggio * 0.72, raggio, d)
		var tono: float = lerpf(lerpf(-0.35, -0.62, fibre), -0.85, bordo)
		return lerpf(-0.9, tono, ombra)
	var angoli: float = 1.0 - 0.55 * pow(absf(u), 2.0)  # piu' scura verso gli angoli
	return 0.85 * angoli * lerpf(0.35, 1.0, ombra)

# Un CAPILLARE nel punto q del bianco? Linee sottili e serpeggianti che partono dagli angoli
# e vanno verso l'iride senza toccarla; nel vero se ne aggiungono (intensita').
func _vena(q: Vector2, iride: Vector2, lato: float) -> bool:
	var raggio := (OCCHIO_B / OCCHIO_A) * 1.05
	if q.distance_to(iride) < raggio * 1.15:
		return false
	var n := 3 + int(4.0 * intensita)
	for j in range(n):
		var h := float(j) * 1.7 + (0.9 if lato > 0.0 else 0.0)
		var esterno := j % 2 == 0                       # meta' dall'angolo esterno, meta' dall'interno
		var u0: float = 0.95 if esterno else -0.92
		if (q.x - u0) * (1.0 if esterno else -1.0) > 0.0:
			continue
		var lungo: float = 0.38 + 0.12 * sin(h * 3.1)
		if absf(q.x - u0) > lungo:
			continue
		var v0: float = 0.11 * sin(h * 2.3) * (OCCHIO_B / OCCHIO_A) * 4.0
		var curva: float = v0 * (1.0 - absf(q.x - u0) / lungo) + 0.025 * sin(q.x * 23.0 + h * 5.0)
		if absf(q.y - curva) < 0.022:
			return true
	return false

# La cella del terminale degli occhi (larghezza del carattere, passo delle righe), una volta sola.
func _misura_cella() -> Vector2:
	if _cella == Vector2.ZERO:
		_cella = Vector2(ceilf(Win95.font(ASCII_FONT).get_char_size(ord("M"), ASCII_PUNTI).x), ASCII_RIGA)
	return _cella

# Rimette tutto com'era: strati liberati.
func pulisci() -> void:
	if _fatta:
		return
	_fatta = true
	set_process(false)
	for n in [_sfondo, _velo, _velo_strato]:
		if n != null and is_instance_valid(n):
			(n as Node).queue_free()
	_sfondo = null
	_velo = null
	_velo_strato = null
	finita.emit()
	queue_free()
