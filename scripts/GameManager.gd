extends Node

# ============================================================
# Stato del run (la partita corrente). Centralizzato qui cosi' che avviare un
# nuovo run o un game over resettino tutto in un punto solo (vedi start_new_run).
# ============================================================

# Seme del run: fissa la randomizzazione (M3) e rende i run riproducibili in debug.
var run_seed: int = 0
# Generatore seminato del run, usato dalla randomizzazione futura.
var rng := RandomNumberGenerator.new()

# Chiavi nascoste nel run (M1): ognuna { index:int, code:String }. La cartella
# segreta valida l'input del giocatore contro questa lista. Generate da
# start_new_run() e disseminate nei contenuti dell'OS (file, nomi di cartelle,
# pagine web, sorgente HTML).
var keys: Array = []

# Parametri delle chiavi (tunabili). Charset senza glifi ambigui (niente O/0, I/1).
const KEY_COUNT := 4
const KEY_LEN := 4
const KEY_CHARS := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"

# Questa variabile rimarrà in memoria per tutto il gioco
var first_time_in_room = true

# Stato di accensione del "case" (il computer). true = acceso: il monitor riceve
# segnale. Si accende/spegne dal pulsante del case nella stanza (o con "Spegni il
# PC" dal menu Start). A PC spento il monitor mostra "nessun segnale".
var pc_on := false

# True dopo aver inserito la password: distingue la schermata di login dal
# desktop. Resta true uscendo con ESC (l'OS continua a girare), torna false allo
# spegnimento. Un PC puo' essere acceso ma non ancora loggato (mostra il login).
var logged_in := false

# True mentre l'overlay di morte e' in corso: evita game over multipli sovrapposti.
var _game_over_active := false

# True da "Inizia" fino alla morte o alla vittoria. Serve ai tasti di debug: nel menu
# non c'e' nessuna partita, quindi non hanno senso (e il pannello F12 mostrerebbe i dati
# della partita precedente, dato che vive sulla radice e sopravvive al cambio di scena).
var run_active := false

# Debug: le minacce si spengono in due gruppi, per provare l'una senza l'altra.
# F11 = quelle della STANZA (ThreatDirector: niente affacci, non puo' uccidere);
# F8 = quelle del PC (VirusDirector: niente virus, il conto si ferma).
var room_threats_enabled := true
var pc_threats_enabled := true
# Il fantasma del PC (bambino o occhi) compare SOPRA le finestre (proprietario, 28/11/2026:
# "fallo sopra le finestre"; prima stava sulla carta da parati, sotto le finestre, e con un
# browser ingrandito non si vedeva). L'interruttore F12 lo rimette sullo sfondo per confronto.
var fantasma_sopra_finestre := true

# DEV-ONLY. Dove e' finita ogni chiave: lo riempiono i generatori dei contenuti
# mentre le piazzano (content.gd, web_runtime.gd) chiamando note_key(). Serve al
# pannello di debug F12: senza, provare una partita vuol dire cercare alla cieca.
var key_hints: Dictionary = {}
# ...e di che TIPO e' ogni chiave in questa partita: la 1 e' un file o una cartella a
# seconda del seme (18/10/2026), quindi il pannello non puo' piu' avere una mappa fissa.
var key_kinds: Dictionary = {}
var _keys_panel: DebugPanel = null   # il pannello di debug F12 (debug_panel.gd)
# Le statistiche della partita, mostrate a fine partita (morte e vittoria) col seme e il
# tempo (proprietario, 25/11/2026). conta() le aumenta dai punti del gioco dove succedono;
# STATISTICHE da' l'ordine e la chiave di testo. tempo_partita conta solo a partita in corso
# e non in pausa (GameManager si ferma con l'albero in pausa).
# Niente nomi dei nemici (proprietario, 26/11/2026): Jester, HaloMan, Ghosty scacciati e i
# virus mortali sventati finiscono tutti in "evitate". I fastidi non contano.
const STATISTICHE := [["evitate", "STATS_AVOIDED"], ["pagine", "STATS_PAGES"],
		["file", "STATS_FILES"], ["tentativi", "STATS_TRIES"]]
var statistiche: Dictionary = {}
# Chiavi TROVATE: indice -> true quando il giocatore apre il posto dove sta (il file, la
# cartella che la mostra, la pagina, il suo sorgente, la foto). Basta aprirlo, senza regolare
# la foto (proprietario, 26/11/2026). Servira' anche alla difficolta' (ROADMAP).
var chiavi_trovate: Dictionary = {}
var tempo_partita := 0.0
var debug_compatto := false          # pannello ridotto alle sole chiavi (resta fra un F12 e l'altro)
var debug_scheda := 0                # la scheda aperta del pannello (Room / PC / Viruses), idem
# DEV-ONLY (20/10/2026, proprietario: "fai in modo che io li possa vedere tutti"): il web
# risponde con TUTTI i siti del catalogo e il portale li elenca tutti, non solo quelli
# estratti stanotte. Le chiavi restano dove il seme le ha messe. Pulsante nel pannello F12.
var debug_tutti_i_siti := false

# ---------------- gli altoparlanti del PC ----------------
# Il volume e il muto dell'icona dell'altoparlante nella barra delle applicazioni del finto
# OS (scripts/os/audio_pc.gd). Stanno qui perche' valgono per tutta la sessione: chi ha
# zittito la musica delle pagine non vuole ritrovarsela accesa alla partita dopo.
var pc_volume := 0.8
var pc_muto := false

# "A capo automatico" del Blocco note (Modifica > A capo automatico). Spento all'inizio,
# com'era nel Blocco note del '95; una volta acceso resta acceso per tutta la sessione,
# cosi' chi l'ha scelto non deve rifarlo a ogni file.
var np_a_capo := false

# ---------------- lingua ----------------
# L'INGLESE e' la lingua base del gioco (scelta del proprietario, 19/09/2026), e va imposto
# a mano: Godot parte dalla lingua del SISTEMA, quindi su una macchina italiana il gioco
# usciva in italiano senza che nessuno l'avesse chiesto (verificato: il locale iniziale era
# it_IT). Le traduzioni stanno in locale/ui.csv, una colonna per lingua; una chiave che
# manca viene mostrata COM'E' (tutta maiuscola), quindi un buco si vede subito a schermo.
const LINGUA_BASE := "en"
const LINGUE := ["en", "it"]         # quelle che il CSV contiene davvero
# Il nome di una lingua si scrive NELLA lingua stessa (endonimo): in un elenco di lingue
# "Italiano" non va tradotto in "Italian", o chi cerca la propria non la riconosce. Percio'
# questi nomi NON stanno in locale/ui.csv.
const NOMI_LINGUA := {"en": "English", "it": "Italiano"}
# La scelta di chi gioca sopravvive alla chiusura del gioco. Un file di impostazioni a se',
# non lo stato del run: questo non si azzera a ogni partita.
const FILE_IMPOSTAZIONI := "user://impostazioni.cfg"

var lingua := LINGUA_BASE

# ---------------- impostazioni VIDEO (Opzioni) ----------------
# Le dimensioni della finestra fra cui scegliere (16:9 e 16:10 comuni; si offrono solo
# quelle che stanno nello schermo).
const RISOLUZIONI: Array[Vector2i] = [
		Vector2i(1280, 720), Vector2i(1280, 800), Vector2i(1366, 768), Vector2i(1440, 900),
		Vector2i(1600, 900), Vector2i(1680, 1050), Vector2i(1920, 1080), Vector2i(1920, 1200),
		Vector2i(2560, 1440), Vector2i(2560, 1600), Vector2i(3840, 2160)]
var schermo_intero := false
var vsync := true
# La finestra in modalita' finestra. ZERO = mai scelta: resta quella del progetto
# (project.godot, 1280x720 per lo sviluppo).
var risoluzione := Vector2i.ZERO
var _video_applicato := false
const BARRA_TITOLO := 40       # altezza della barra del titolo di Windows, circa

func _ready() -> void:
	# la lingua scelta nelle Opzioni, o l'inglese la prima volta. salva = false: qui si
	# sta RILEGGENDO una scelta, non facendone una nuova.
	set_lingua(_lingua_salvata(), false)
	_carica_video()
	# DEV-ONLY: il contatore degli FPS (scripts/fps_counter.gd), solo nelle build di debug.
	# Differito: durante il _ready degli autoload la radice sta ancora aggiungendo figli.
	if OS.is_debug_build():
		get_tree().root.add_child.call_deferred(FpsCounter.new())

# Il nome da mostrare per un codice lingua ("it" -> "Italiano").
func nome_lingua(codice: String) -> String:
	return str(NOMI_LINGUA.get(codice, codice))

# Cambia lingua a gioco avviato: la chiamera' il menu Opzioni (M6).
# Quello che passa da tr() si aggiorna quando l'interfaccia viene ricostruita -- e nell'OS
# succede a ogni apertura di finestra, quindi in pratica basta riaprire quello che si sta
# guardando. Il testo DENTRO il gioco (pagine web, nomi dei file) segue la lingua dalla
# generazione del run: cambiarla a metta' partita non riscrive il PC, ed e' giusto cosi'.
# salva = false quando la lingua la cambia il CODICE e non chi gioca (i test, che girano
# le due lingue e poi rimettono quella base): un test non deve riscrivere l'impostazione
# di chi gioca.
func set_lingua(codice: String, salva := true) -> void:
	if not LINGUE.has(codice):
		codice = LINGUA_BASE
	lingua = codice
	TranslationServer.set_locale(codice)
	if salva:
		_salva_lingua(codice)

func _lingua_salvata() -> String:
	var cfg := ConfigFile.new()
	if cfg.load(FILE_IMPOSTAZIONI) != OK:
		return LINGUA_BASE           # nessun file: prima partita
	var c := str(cfg.get_value("gioco", "lingua", LINGUA_BASE))
	return c if LINGUE.has(c) else LINGUA_BASE

func _salva_lingua(codice: String) -> void:
	var cfg := ConfigFile.new()
	cfg.load(FILE_IMPOSTAZIONI)      # rilegge prima di scrivere: le altre impostazioni restano
	cfg.set_value("gioco", "lingua", codice)
	var err := cfg.save(FILE_IMPOSTAZIONI)
	if err != OK:
		push_warning("settings not saved (error %d)" % err)

# Le impostazioni video salvate si APPLICANO solo dal menu principale (main_menu.gd), una
# volta per avvio: i test e le scene aperte dall'editor (main.tscn diretta) restano nella
# finestra del progetto, qualunque cosa abbia scelto chi gioca.
func applica_video_salvato() -> void:
	if _video_applicato:
		return
	_video_applicato = true
	_applica_video()

func set_schermo_intero(on: bool) -> void:
	schermo_intero = on
	_applica_video()
	_salva_video()

func set_vsync(on: bool) -> void:
	vsync = on
	_applica_video()
	_salva_video()

func set_risoluzione(r: Vector2i) -> void:
	risoluzione = r
	_applica_video()
	_salva_video()

# Le dimensioni che stanno nello schermo. Una grande QUANTO lo schermo (1920x1080 su uno
# schermo 1920x1080) si offre lo stesso, per scelta del proprietario (23/10/2026): lo copre
# tutto e sembra a schermo intero, con la barra del titolo appena fuori.
func risoluzioni_possibili() -> Array[Vector2i]:
	var schermo := DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())
	var out: Array[Vector2i] = []
	for r in RISOLUZIONI:
		if r.x <= schermo.x and r.y <= schermo.y:
			out.append(r)
	if out.is_empty():
		out.append(RISOLUZIONI[0])
	return out

# La finestra com'e' adesso (per segnare la risoluzione attiva anche se mai scelta).
func risoluzione_attuale() -> Vector2i:
	return risoluzione if risoluzione != Vector2i.ZERO else DisplayServer.window_get_size()

func _applica_video() -> void:
	DisplayServer.window_set_vsync_mode(
			DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	if schermo_intero:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	if risoluzione != Vector2i.ZERO:
		# una scelta salvata che non sta piu' (schermo cambiato, o salvata prima di questo
		# controllo): la piu' grande che sta
		var possibili := risoluzioni_possibili()
		if not possibili.has(risoluzione):
			risoluzione = possibili[possibili.size() - 1]
		DisplayServer.window_set_size(risoluzione)
		# centrata nello spazio utile (senza barra delle applicazioni); se non ci sta, dal suo
		# angolo in alto a sinistra, con la barra del titolo dentro lo schermo
		var utile := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
		var pos := utile.position + (utile.size - risoluzione) / 2 + Vector2i(0, BARRA_TITOLO / 2)
		pos.x = maxi(pos.x, utile.position.x)
		pos.y = maxi(pos.y, utile.position.y + BARRA_TITOLO)
		DisplayServer.window_set_position(pos)

func _carica_video() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(FILE_IMPOSTAZIONI) != OK:
		return
	schermo_intero = bool(cfg.get_value("video", "schermo_intero", false))
	vsync = bool(cfg.get_value("video", "vsync", true))
	var r = cfg.get_value("video", "risoluzione", Vector2i.ZERO)
	risoluzione = r if r is Vector2i else Vector2i.ZERO

func _salva_video() -> void:
	var cfg := ConfigFile.new()
	cfg.load(FILE_IMPOSTAZIONI)      # rilegge prima di scrivere: la lingua resta
	cfg.set_value("video", "schermo_intero", schermo_intero)
	cfg.set_value("video", "vsync", vsync)
	cfg.set_value("video", "risoluzione", risoluzione)
	var err := cfg.save(FILE_IMPOSTAZIONI)
	if err != OK:
		push_warning("settings not saved (error %d)" % err)

# ---------------- ciclo di vita del run ----------------

# Avvia una nuova partita: fissa il seme, azzera lo stato del PC e ricostruisce
# il filesystem da zero. Lo chiama il menu allo "Start" (e restart()).
# new_seed = 0 -> ne genera uno casuale (run normale); un seme esplicito = debug.

func start_new_run(new_seed: int = 0) -> void:
	run_seed = new_seed if new_seed != 0 else randi()
	rng.seed = run_seed
	_generate_keys()          # genera le chiavi PRIMA di costruire i contenuti che le ospitano
	key_hints.clear()         # le posizioni le riannotano i generatori qui sotto
	key_kinds.clear()
	statistiche.clear()
	chiavi_trovate.clear()
	tempo_partita = 0.0
	first_time_in_room = true
	pc_on = false
	logged_in = false
	_game_over_active = false
	VFS.build_run(run_seed)    # filesystem fresco: "perdere -> run nuovo" riparte pulito
	BrowserApp.reset_pages()   # pagine web rigenerate per il nuovo run (con le nuove chiavi)
	run_active = true
	_refresh_keys_panel()      # se il pannello di debug e' aperto, mostra la partita NUOVA

# Fine partita: lo chiameranno i nemici (M4), dalla stanza o dal PC. Mostra
# l'overlay di morte (jumpscare -> schermata GAME OVER -> menu), sopra a tutto.
# cause = chi/cosa ha ucciso il giocatore (gancio: in M4 sceglie il sottotitolo).
func game_over(cause := "") -> void:
	if _game_over_active:
		return
	_game_over_active = true
	finish_run()               # niente pannello di debug appeso sopra la morte e il menu
	print("[GameManager] game_over(", cause, ")")
	var ds = load("res://scripts/death_screen.gd").new()
	ds.cause = cause
	# alla radice: copre stanza E vista PC, regge il cambio scena. call_deferred:
	# sicuro anche se game_over scatta mentre l'albero sta costruendo dei nodi.
	get_tree().root.add_child.call_deferred(ds)

# Fine della partita (morte o vittoria): da qui in poi non c'e' piu' nulla da mostrare,
# quindi si chiude il pannello di debug e i tasti di debug si disattivano. La chiamano
# game_over() e player._on_game_won().
func _process(delta: float) -> void:
	if run_active:
		tempo_partita += delta

func conta(nome: String) -> void:
	statistiche[nome] = int(statistiche.get(nome, 0)) + 1

# Il giocatore ha davanti questo testo (un file, una pagina, un nome di cartella...): ogni
# chiave del run che ci compare scritta e' trovata. Si cerca l'etichetta intera ("2-ABCD"):
# nessun altro testo del gioco ha quella forma (regola dei siti e del disco).
func scopri_in(testo: String) -> void:
	for k in keys:
		var label := key_label(int(k.get("index", 0)))
		if label != "" and testo.contains(label):
			chiavi_trovate[int(k["index"])] = true

# Il riepilogo di fine partita, una voce per riga: tempo, chiavi trovate (solo da morto: a
# vittoria sono per forza tutte) e le statistiche. Il seme sta a parte: pulsante_seme().
func riepilogo(vinto := false) -> String:
	var s := int(tempo_partita)
	var righe: PackedStringArray = [tr("STATS_TIME") % ("%d:%02d" % [s / 60, s % 60])]
	if not vinto:
		righe.append(tr("STATS_KEYS") % [chiavi_trovate.size(), KEY_COUNT])
	for st in STATISTICHE:
		righe.append(tr(str(st[1])) % int(statistiche.get(str(st[0]), 0)))
	return "
".join(righe)

# Il seme a fine partita, come pulsante: un clic lo copia negli appunti, per rigiocare la
# stessa partita dal menu (proprietario, 26/11/2026). Lo usano morte e vittoria.
func pulsante_seme() -> Button:
	var b := Button.new()
	b.name = "Seme"
	b.flat = true
	b.text = tr("STATS_SEED") % run_seed
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", 22)
	for stato in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(stato, Color(0.6, 0.6, 0.6) if stato == "font_color" else Color(0.85, 0.85, 0.85))
	var seme := run_seed   # copiato ora: il menu potrebbe avviarne un altro prima del clic
	b.pressed.connect(func():
		DisplayServer.clipboard_set(str(seme))
		b.text = tr("STATS_SEED_COPIED") % seme)
	return b

func finish_run() -> void:
	run_active = false
	close_keys_panel()

# Ricomincia da capo: nuovo seme, filesystem ricostruito, stato azzerato.
# (Non usato dal flusso di morte, che torna al menu; resta come hook per M4 / "Riprova".)
func restart() -> void:
	start_new_run()

# DEV-ONLY: F12 apre il PANNELLO DI DEBUG (scripts/debug_panel.gd: chiavi, stato delle
# minacce, pulsanti per far partire ogni virus e apparizione), F10 forza il game over (per
# provare jumpscare/flusso), F11 accende/spegne le minacce della STANZA, F8 quelle del PC
# (F9, far partire un virus, sta in virus_director.gd). Da togliere prima del rilascio.
# Tutto il testo di debug -- pannello e console -- e' in INGLESE, in ogni lingua del
# gioco (richiesta del proprietario, 18/10/2026): non e' testo per chi gioca, e non passa
# dal CSV. I nomi delle cose del gioco che compaiono nelle note (file, cartelle, siti)
# restano invece quelli che il giocatore vede.
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F12:
			toggle_keys_panel()
		elif event.keycode == KEY_F10:
			if run_active:
				game_over("debug")
			else:
				print("[GameManager] F10 ignored: no run in progress")
		elif event.keycode == KEY_F11:
			imposta_minacce_stanza(not room_threats_enabled)
		elif event.keycode == KEY_F8:
			imposta_minacce_pc(not pc_threats_enabled)

# I due interruttori del debug: li usano i tasti F11/F8 E i pulsanti del pannello.
func imposta_minacce_stanza(on: bool) -> void:
	room_threats_enabled = on
	print("[GameManager] room threats (F11): ", _on_off(on))
	_refresh_keys_panel()

func imposta_minacce_pc(on: bool) -> void:
	pc_threats_enabled = on
	print("[GameManager] PC threats (F8): ", _on_off(on))
	_refresh_keys_panel()

static func _on_off(v: bool) -> String:
	return "ON" if v else "OFF"

# ---------------- chiavi (M1) ----------------

# Genera le chiavi del run con l'RNG seminato (codici riproducibili in debug).
func _generate_keys() -> void:
	keys.clear()
	for i in range(KEY_COUNT):
		var code := ""
		for _c in range(KEY_LEN):
			code += KEY_CHARS[rng.randi() % KEY_CHARS.length()]
		keys.append({"index": i + 1, "code": code})

# Codice della chiave con indice dato (1-based); "" se non esiste.
func key_code(index: int) -> String:
	for k in keys:
		if int(k.get("index", 0)) == index:
			return str(k.get("code", ""))
	return ""

# Etichetta completa della chiave, formato "<indice>-<codice>" (es. "1-Q9FY").
# Stringa vuota se la chiave non esiste. E' COSI' che la chiave appare nei contenuti
# e va digitata: il prefisso dice a quale riga appartiene.
func key_label(index: int) -> String:
	var c := key_code(index)
	return ("%d-%s" % [index, c]) if c != "" else ""

# True se le righe digitate corrispondono alle chiavi del run. Nel campo si scrive
# solo il CODICE nudo ("Q9FY"); e' la RIGA a dire a quale chiave appartiene:
# rows[i] deve combaciare col codice della chiave di indice i+1. Maiuscolo, spazi
# ignorati; input parziale / codice nella riga sbagliata -> false.
func check_keys(rows: Array) -> bool:
	if rows.size() != keys.size():
		return false
	for k in keys:
		var idx: int = int(k.get("index", 0)) - 1
		if idx < 0 or idx >= rows.size():
			return false
		var got: String = str(rows[idx]).strip_edges().replace(" ", "").to_upper()
		if got != str(k.get("code", "")).to_upper():
			return false
	return true

# ---------------- DEV-ONLY: chiavi e nascondigli (F12) ----------------

# Annota dove e' stata piazzata una chiave (lo chiamano i generatori dei contenuti).
func note_key(index: int, dove: String, tipo := "") -> void:
	key_hints[index] = dove
	if tipo != "":
		key_kinds[index] = tipo

# Rapporto sintetico: intestazione con seme e stato delle minacce, poi una riga
# per chiave (codice, tipo, dove sta).
func keys_report() -> String:
	var out := "KEYS  seed %d  -  room threats %s  -  PC threats %s\n" % [run_seed,
			_on_off(room_threats_enabled), _on_off(pc_threats_enabled)]
	for i in range(1, KEY_COUNT + 1):
		out += "%-8s %-6s %s\n" % [key_label(i), key_kind(i), str(key_hints.get(i, "-"))]
	return out.strip_edges()

# Il tipo della chiave: la 1 la dice chi l'ha piazzata (FILE o FOLDER); 2 e 3 web, 4 immagine.
func key_kind(index: int) -> String:
	return str(key_kinds.get(index, {1: "DISK", 2: "WEB", 3: "WEB", 4: "IMAGE"}.get(index, "?")))

# Mostra/nasconde il pannello di debug con le chiavi; stampa lo stesso in console.
# CanvasLayer alla radice: si vede sia in stanza sia dentro il PC.
func toggle_keys_panel() -> void:
	if _keys_panel != null and is_instance_valid(_keys_panel):
		close_keys_panel()
		return
	if not run_active:
		# nel menu non c'e' niente da mostrare: aprirlo farebbe vedere i dati del run
		# precedente (il pannello sta sulla radice e sopravvive al cambio di scena)
		print("[GameManager] F12 ignored: no run in progress")
		return
	print("\n" + keys_report())
	var p := DebugPanel.new()
	get_tree().root.add_child(p)
	_keys_panel = p
	_refresh_keys_panel()

# Chiude il pannello di debug, se aperto.
func close_keys_panel() -> void:
	if _keys_panel != null and is_instance_valid(_keys_panel):
		_keys_panel.queue_free()
	_keys_panel = null

# Riscrive il pannello (se aperto): lo usano anche F8 e F11, cosi' lo stato delle minacce
# si vede cambiare sul momento (il resto lo riscrive lui, quattro volte al secondo).
func _refresh_keys_panel() -> void:
	if debug_aperto():
		_keys_panel.aggiorna()

func debug_aperto() -> bool:
	return _keys_panel != null and is_instance_valid(_keys_panel)

# Il mouse e' sopra il pannello di debug? player.gd allora non lo gira ne' alla stanza ne'
# al PC: e' del pannello.
func debug_sotto_mouse(pos: Vector2) -> bool:
	return debug_aperto() and _keys_panel.sotto(pos)

# Tutto il testo del pannello ("" se chiuso): per i test.
func debug_testo() -> String:
	return _keys_panel.testo() if debug_aperto() else ""
