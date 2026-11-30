# The tests

What every test proves and how it was sabotaged. Run them through the godot-tester agent (see CLAUDE.md).

Moved here from CLAUDE.md on 2026-10-22, word for word (CLAUDE.md now keeps only a one-line map).

## OS size in the harnesses (2026-11-27)

The OS runs at 1280x960 (`OS_SIZE`, shown at 1440x1080). Every OS harness takes its size from
`preload("res://scripts/player.gd").OS_SIZE`, no hard-coded 1440x1080. Exception:
`selection_ghost.gd` (run with -s, which does not see the GameManager autoload, so it cannot
preload player.gd) has a literal 1280x960 with a comment: change it with OS_SIZE. Also:
browser_click_test / browser_e2e pixel scans and selection_ghost's empty-area click are bounded
to VP_SIZE; browser_e2e TABELLA_LARGHEZZA threshold is 90% of VP_SIZE.x; virus_test maps the
debug-panel point with `_player.schermo_a_os()`; crt_look_check / glitch_look_check compute the
OS->screen scale from OS_SIZE.y; icone_check places the browser at (160,80). A test that pushes
screen coordinates into the room must use `schermo_a_os()`.

## Files

### `tests/`

- Dev test scripts (run with -s or as scene, see WEB_AUTHORING.md):

- web_moduli_test.tscn/.gd (2026-10-24, headless: the browser's forms. Typing, Backspace, ESC,
  checkbox, exclusive radios, drop-down, submit to a cgi -> 500 page with the query in the address
  bar, Enter submits to a page of the site, reset, status bar on link hover and back, vlink colour).
  2026-10-25: the drop-down opens after a couple of frames (the browser first looks for the select
  box), so the test WAITS (up to 20 frames) for `_tend_panel.visible` before reading the items.
  TENDINA_APERTA (2 items), TENDINA_VOCE_ACCESA (the first item, the chosen one, has the navy
  `Win95.C_TITLE_TEXT` font colour when it opens) and TENDINA_SCELTA run headless;
  TENDINA_SOTTO_LA_CASELLA (list at the box's left/bottom, same width) runs ONLY when windowed
  (`DisplayServer.get_name() != "headless"`: headless draws nothing, `rettangolo_di` returns Rect2()
  and the real proof is in browser_click_test section 9).
- html_bb_test.gd 2026-10-24 additions: forms (moduli_ctx, input_valore, input_password, checkbox,
  radio, select, textarea, button, reset, hidden), text tags (pre_spazi, tt, strike, small, address),
  vlink_visto / vlink_non_visto. pause_test and rinomina_test still pass.
- html_bb_test.gd 2026-10-25 additions, the real-life controls: pulsante_menu (a `type=button`
  with `onclick="location.href='index.html'"` compiles to a link to that address),
  campo_vuoto_cliccabile (an empty field's line ends with a 19 px high transparent spacer followed by
  a newline, so the whole box answers the click), campo_misura_fissa (60 `x` in a `size=10` field: the 60-`x` string does not appear
  whole in the output, the text is cut to the box), campo_font_suo (a field inside `<font face=Times><b>` still has
  `[font_size=14]`), textarea_tre_righe (`rows=3` draws three 19 px lines).
- html_bb_test.gd 2026-10-25 changes (cursor/crisp text/margins pass): pulsante_menu now expects the
  meta `__vai:index.html` (button menus are `__vai:` links); the expectations of campo_vuoto_cliccabile,
  input_valore (the caret is `ciao[blink]|[/blink]`), select and textarea follow the new box (3 px
  spacer first, `spacer.png[/img]Due[img`); face_serif expects `Win95.percorso_font_pagina("serif")`
  (the crisp font's path, not the plain file); marquee_v expects ` v=35 dir=l mode=s n=` (the char
  count). The key-injection invariant (`_invariante`) now strips EMPTY pairs of FORMAT tags before
  comparing (`_senza_vuoti`: color, font_size, font, bgcolor, b, i, u, s, center, left, right, code,
  blink), because the new vertical margins (`HtmlBB._spazio`) add or drop such pairs depending on what
  precedes; an empty `[cell][/cell]` or a table still counts, so a lost cell is still caught.
- html_bb_test.gd 2026-10-25 (later, buttons as drawn push buttons): input_submit, button and
  pulsante_menu no longer expect a table with a text label. input_submit expects
  `[url=__invia:0][img]` + `HtmlBB.tex_pulsante("Vai", false)` + `[/img][/url]`; button
  (`<button type=submit><b>Entra</b></button>`) expects `[url=__invia:0][img]` +
  `HtmlBB.tex_pulsante("Entra", false)` (the markup inside is dropped, only the text counts);
  pulsante_menu expects `[url=__vai:index.html][img]`. New pulsante_premuto_registrato: the "_giu"
  path returned by `HtmlBB.tex_pulsante("Vai", true)` loads a texture (`load(...) != null`), i.e. the
  pressed image really is registered on its virtual path. Headless (the button is drawn without a
  window).
- html_bb_test.gd (compiler unit test + the per-page census of
  hiding spots, over EVERY language folder, headless). 2026-10-23, check "nbsp":
  `a&nbsp;&nbsp;&nbsp;b  c` compiles to `a   b c` (&nbsp; survives the whitespace
  collapsing). 2026-10-23, section
  _prova_varieta: the gif path, font families + the bold/italic FILES, <td width>
  px and %, a nested table's width relative to its cell, bordercolor, marquee
  (incl. the in-cell and too-long static fallback), blink, bgsound/embed in ctx and
  the player links, anchors never inside moving text, tiled-background textures,
  2026-10-24, narrow tables: stretta_centrata (a 500 px centred table in a 904 page gets
  3 columns with a 200 px filler), stretta_niente_center (no [center] is emitted),
  stretta_sinistra / stretta_sinistra_resto (50% left-aligned: 2 columns, 398 px filler),
  piena_non_stretta (a 100% table is NOT wrapped), hr_in_cella (an `<hr>` in a 400 px cell
  with padding 0 is `width=396`); the expected widths of the other table checks were updated
  for CELLA_EXTRA = 4,

- gif_test.gd (-s, headless, 2026-10-23: every web/img/*.gif decodes; frame
  counts and delays, colours, transparency, disposal 2/3, the textures
  (animated vs single frame), broken files rejected, interlace. Sabotaged:
  LZW code-size growth broken - red). 2026-11-26: the fixtures follow the new files from
  tools/web/fonti.py: busta = 6 frames x 100 ms, opaque pixel (57,44), disposal pixel (39,45)
  opaque in frame 0 and empty in frame 3; globo = 36 frames,

- midi_test.gd (-s, headless, 2026-10-23: a hand-built SMF with a tempo change,
  running status and drums; the real melodies of web/audio parse; the render is
  not silent, stays limited and ends in a silent tail; the stream loops and
  the cache answers. Sabotaged: tempo changes ignored - red),

- web_media_test.tscn/.gd (headless, 2026-10-23, the real BrowserApp: <bgsound>
  starts only when the load ENDS and loops; navigating stops it; <embed
  autostart=false> stays mute, its play/stop links work and do not navigate (2026-10-25,
  EMBED_LETTORE: the compiled page holds the drawn player, `[url=__audio:play][img]` and
  `[url=__audio:stop][img]`); the
  tiled background shows, scrolls with the page and is removed on the next
  page; marquee/blink leave no printed tags. Section 6 (PC audio): the music plays on
  bus "PC"; inside the PC the sound is clean; in the room it is muffled, with echo and
  quieter; monitor on the right -> pan right; back turned -> darker and quieter),

- disco_casuale_test.tscn/.gd (the RANDOM disk, headless, and the
  guard for whoever edits the catalog: every entry translated in
  every language, names unique per language case-insensitively,
  valid zones, no text shaped like a key; over 80 seeds x 2
  languages the skeleton is always there, My Pictures always in
  place with its photos and nothing from the catalog in it, 2-3
  horror per run, no duplicate names in a folder, no {PROG} left, no
  banned characters below the drives, key 1 on the disk and the
  web keys NOT on it, and over 80 seeds key 1 is a FILE and a
  FOLDER at least 30% of the time each (sabotaged: always a file -
  red); same seed = same disk, 80 seeds = 80 different disks, both
  languages the same SHAPE with the same entries; and EVERY catalog
  entry - files, user folders, programs, extra folders - shows up at
  least once, so a wrong zone is caught. Sabotaged: a zone that never
  fills, a choice made on the translated name, My Pictures among the
  places, a fake code in a horror text - all red),

- filesystem_test.tscn/.gd (the SHAPE of the disk: My Computer
  lists the units, the boot files are in the ROOT of C: and not
  duplicated in the system folder, C:\WHALE holds SYSTEM/FONTS/
  TEMP/Desktop/Start Menu/Favorites, VFS.get_desktop() finds the
  Desktop THERE with the secret folder in it - if that path missed,
  the whole desktop would silently go empty - the photos are in
  My Documents\My Pictures, a binary reads as a binary and is
  stable, no translation key reaches the screen as a name or a
  content, key 1 is found EXACTLY in the way the panel declares
  (FILE = once in a file's content, FOLDER = once in a name) with a
  DOS path in the F12 panel, the web keys are not on the disk, and the two languages produce the SAME NUMBER of nodes
  with the system names identical and the user ones translated
  - headless),

- esplora_chrome_test.tscn/.gd (WINDOWED - it reads pixels. The
  explorer's CHROME, the twin of
  browser_chrome_test: every menu opens a non-empty dropdown, there
  are working AND grey entries (with "Modifica" grey in full, on
  purpose), the fake toolbar buttons are disabled AND callback-less,
  Back/Up/Delete/the address arrow tell the truth about the state
  and light up once there is somewhere to go or something selected,
  the PROTECTED folder cannot be deleted from either the button or
  the context menu - binning it would make the run unwinnable - and
  no enabled chrome button is left without a callback - headless),

- esplora_griglia_test.tscn/.gd (the explorer's icon grid follows
  the window width: fewer columns when narrow, never zero, never
  wider than the visible area - and if the layout re-entered its
  own loop the test would hang instead of finishing, which is how
  it reports that - headless),

- options_test.tscn/.gd (the OPTIONS menu: the button must be
  ENABLED and must OPEN the screen - it used to be disabled in the
  scene with a callback that quit the game, so if that came back
  the test would die without printing a result, which is the
  signal; one screen at a time; a button per language with its
  endonym, the current one marked; choosing one must change the
  locale AND re-translate both the screen and the menu behind it
  (which had taken its labels from tr() in the other language);
  the choice must be SAVED to user://impostazioni.cfg; "Back"
  closes and it reopens. It restores the language that was saved
  before it ran - headless),

- bb_dump.gd (DEV TOOL, not a test; `-s`, headless, 2026-11-20): compiles every page with HtmlBB and
  writes all the BBCode to one file. Dump before and after reformatting the sources and diff: after
  `sito.py snellisci` the only difference left was invisible trailing spaces at the end of left-aligned
  lines, so the reformat changes nothing the player sees. Since 2026-11-20 it also writes, per page,
  "ANCORE visibili/sorgente": the `WebAnchor.ancore()` spot counts per type (used to prove
  `sito.py dialetti` changed no spot: BBCode and counts identical before/after),
- html_bb_test.gd, 2026-11-30: new check `stile_<page>/<type>@<pos>` inside `_invariante`, for every
  RIGA / CODA_PARAGRAFO / CODA_CELLA anchor of every page. Measured on the COMPILED BBCode
  (independent of web_anchor): the phrase must have the same font family and size (bold/italic
  variants ignored; Arimo and 16 px = browser base) as the text before it (CODA) or the nearest prose
  above/below (RIGA; text from 18 px up = heading). Helpers `_testo_stili` (text runs with style;
  skips [img] content, a file path, and form-control labels at 14 px), `_stile_di`, `_px`. Sabotage:
  with the old code (Arial 2 fixed, coda without font) it fails 3558 times. The test now takes about
  8 minutes (it was faster). web_key_inject also passes.
- html_bb_test.gd, 2026-11-20: the old check `senza_commenti_<page>` (no `<!--` in a page, "the
  scanner assumes no comments") is replaced by `ancore_fuori_dai_commenti_<page>`: no key spot may
  fall inside an existing comment (WebAnchor already skips comments). Why: the source dialects
  put comments in the pages. siti_catalogo_test: the href regex is case-insensitive (`HREF=`),

- siti_catalogo_test.tscn/.gd (the SITE CATALOG, headless: every site
  has all its pages in every language and no page outside its list,
  domains never repeat, NO TEXT SHAPED LIKE A KEY in any page (dates
  with slashes!), a "completo" site has at least COMPLETO_PAGINE (1) pages and
  COMPLETO_TESTO (2000) characters per language (5 and 6000 until 2026-11-20), the run pick on a FAKE
  30-site catalog gives SITI_MIN..SITI_MAX (10) sites, 4-5 lore, a father and a young-man site, the
  same for the same seed and every site over 300 seeds, addresses of
  subpages and ~user pages resolve, a relative link stays in its site,
  and a site not in the run does not answer. Plus the owner's rules of
  2026-10-20: SITI_CHIUSI (no link to another site of the catalog),
  MODULI_NEL_SITO (check 8; was NIENTE_CONTROLLI until 2026-10-24: a form's action must be empty,
  a page of the site or a script of its own server, never http/www/mailto),
  NIENTE_DATE_RELATIVE and NIENTE_DATE_DOPO_1999, and DEBUG_TUTTI_I_SITI
  (the F12 switch opens every site, keeps the keys where they were,
  and closes them again). 2026-10-23, check 10 MEDIA_ESISTONO: every file
  referenced by an <img>, <embed>, <bgsound> or <body background> must exist
  (MEDIA_ROTTI is the list of INTENDED broken images, empty today). Sabotaged: a relative link leaving its site,
  the pick without the lore rule, a complete site with 2 pages, a date
  in 2000, the debug switch ignored - all red; the three rules went red
  on the real defects before they were fixed). 2026-10-25: SITI_CHIUSI also reads the targets of
  button menus (`onclick="location.href='x.html'"`),

- siti_audit_test.tscn/.gd (2026-10-25, headless, SLOW: ~13 minutes, its own timeout LIMITE =
  1500 s; owner asked for "test accurati" to find the problems of the sites and components. For
  every language (en, it) it rebuilds the web with `debug_tutti_i_siti` on, and opens EVERY page of
  EVERY site of the catalog in the REAL BrowserApp at the in-game window size (820x560 host in a
  SubViewport of OS_SIZE (1440x1080 when written, 1280x960 since 2026-11-27), `attesa_scala = 0`), using it as the player would. Checks, each printed as
  `PASS/FAIL name (N verifiche, M problemi)` with the first 25 problems and the page:
  APRE (the page opens: not the 404, not "server not found"); LARGHEZZA (the content is at most
  `_page_width() + PageView.PAD` wide, so nothing ends under the scrollbar strip); RESIDUI (the
  visible text contains no HTML tag, BBCode tag or `&entity;`, except text deliberately written as
  `&lt;..&gt;` / `&amp;..` in the source: chat nicks, the provider's HTML lesson); IMMAGINI (no
  `_rotta_.imgtex` placeholder in the page: no broken `src=`); LINK (every `[url]` that is not an
  internal `__` meta leads to a page that exists, the portal, an address listed in the site's
  `morti`, or a site's deliberate `.../removed` page); CAMPI (for every text/password/textarea:
  activating, typing a little, typing a lot (90 characters), pressing Enter 12 times in a textarea,
  clearing and leaving the field never change the content size of the page by more than 1 px);
  SPUNTE (ticking a checkbox/radio and choosing each option of a select never change the size);
  INVIO (every form, sent from a freshly opened page, lands on the 500 page or on a page of its own
  site); MENU (every button menu found in the source opens exactly the page its link resolves to).
  Prints `RISULTATO: PASS` or `FAIL -> N problemi`. Run it when the browser, the compiler or any
  page changes in a way that can move widths; not on every change (13 min). Run it through
  godot-tester with a long timeout. Sabotages: not recorded here, none was run for this entry
  when it was written),

- siti_check.tscn/.gd (dev tool, WINDOWED: the real browser in the real
  room through the CRT, maximized, on the sample pages or the ones
  after "--" (first the language: "-- en forum/index") ->
  user://sito_<site>_<page>.png, to judge a site by eye. 2026-10-25: a page argument ending
  with "!" ("forum/index!") is also photographed with its source open in Notepad ("Origine")
  -> user://sorgente_<site>_<page>.png),

- notepad_check.tscn/.gd (dev tool, WINDOWED, 2026-11-20: the real desktop + Notepad on a text
  with long lines at widths 560 / 300 / 220, Word Wrap off and on, and the Edit menu open at 560
  -> user://notepad_<560|300|220>[_acapo].png, to judge by eye the menu bar wrapping to a second
  row, the horizontal scrollbar and the ellipsis title. No asserts, no sabotages),

- vassoio_check.tscn/.gd (dev tool, WINDOWED: the taskbar tray with the
  volume popup open, then muted -> user://vassoio_volume.png and
  user://vassoio_muto.png, the bottom-right corner at 2x, to judge by eye
  that nothing overflows and that slider/checkbox match the Win95 theme),

- web_locale_test.tscn/.gd (the game in every language: every page
  must EXIST in that language - read_page's fallback to "en" would
  otherwise hide an untranslated page behind an English one, green
  test and an English page inside an Italian game; every href must
  lead somewhere in the SAME language, which catches the easy
  mistake of an Italian link left in an English page; the generated
  gateway must carry no {placeholder} left over, no translation key
  in the clear and no domain of the other language; address -> page
  -> address must close for the whole table; BOTH web keys must land
  on a carrier that exists in that language with a TRANSLATED
  sentence; and the two languages must actually differ, or a
  translation that never gets applied would pass everything else
  - headless),

- browser_click_test.tscn/.gd (mouse behavior: click/double click/
  drag/links/cursor - incl. the I-beam being ONLY over glyphs, empty
  space inside the page and inside a TABLE must give the arrow;
  glyph points are found by LOCAL CONTRAST, not by differing from the
  page background, or a point on a coloured cell would pass as "text"
  and the cursor checks would be fake, windowed). 2026-10-25: `_forma_dopo_hover` now asks
  `PageView.cursore_a` (the game's path: `OSDesktop.cursor_shape_at`), not the bare RichTextLabel,
  which puts the hand on every link; the safety timeout is 150 s. New section 9 (`_prova_moduli`)
  loads a small form (a text field, a 3-option select, a submit button) and finds each control's box
  with `PageView.rettangolo_di`: CURSORE_CAMPO (I-beam on the field), CURSORE_CAMPO_BORDO (I-beam 3 px
  from the field's left edge), CURSORE_TENDINA (arrow) and CURSORE_PULSANTE (CORRECTED later the same
  day: the HAND, it was the arrow; the submit button is a button now), PULSANTE_SI_ABBASSA (new: after
  the hover has let the page find the button's rect, a left press on the button's centre makes
  `PageView.pulsante_premuto()` true, and the release away from it - 40 px to the left - makes it
  false; fails if either half is wrong), CAMPO_CLIC_BORDO (a click
  3 px from the left edge activates the field), TENDINA_SOTTO_LA_CASELLA (the open list sits at the
  box's left and bottom, within 2 px, and is as wide as the box), TENDINA_SCEGLIE (clicking the
  second item sets the value `b` and closes the list). If the controls cannot be found it prints
  FAIL MODULI_TROVATI. Sabotages: none recorded when this was written,

- photo_key_test.tscn/.gd (REWRITTEN 2026-11-27, HEADLESS, 120 seeds: the recipe is one slider
  with an allowed direction (`VERSI`); reveal zero at rest (B_A_RIPOSO_ZERO); the right slider at
  its end > 0.95; wrong direction ~0; monotonic and gradual along the travel; every wrong slider
  alone at either end ~0; the fallback with three sliders at the end > 0.95; stand-out >=
  CODE_STACCO_MIN; recipes and carriers vary. Sabotage: forcing the reveal to 1 turns
  B_A_RIPOSO_ZERO red. Check G_STACCA (2026-11-28) recomputes `OSContent._leggibilita` on the real
  pixels at the code's uv; sabotaged with the old average-only measure it goes red on seeds 5084
  foggy_pier, 5602 rocking_chair, 5665 basement_corridor_figure).
  KNOWN PRE-EXISTING ISSUE: photo_chain_test (windowed) fails GRADUALE identically with and without
  the legibility change: with recipe "detail up" the screen "cuore" is already ~179.6 levels at 40%
  of the travel vs 179.3 at the end. Not caused by it, not fixed,

- photo_lab.tscn/.gd (NEW 2026-11-27, dev tool, WINDOWED, English UI: the real viewer + a photo
  picker; recipe seed -> slider + direction; "Show the solution" pushes the right slider to its
  end; code position/rotation; live "taste" sliders for DIR_INIZIO, DIR_PIENO, TOT_INIZIO,
  TOT_PIENO, CODE_FORZA, CODE_OPACITA (static vars for that reason); live reveal %),

- photo_file_key_test.tscn/.gd (the photo key's SECOND route, the code
  in the file's BYTES: over 40 seeds both routes occur, FILE mode keeps
  the code out of the pixels and PIXEL mode out of the dump, decoys stay
  clean, and the comment's position in the dump varies — headless),

- seme_menu_test.tscn/.gd (headless, 2026-11-25: Start opens the new-game screen and does not
  start yet (AVVIA_APRE_LA_SCELTA); the seed field keeps digits only and "Gioca" stays disabled
  without a valid seed (CAMPO_SOLO_CIFRE); the same seed gives the same keys, sites and disk and
  another seed does not (STESSO_SEME_STESSA_PARTITA); "Gioca" starts the run with the typed seed
  (AVVIA_USA_IL_SEME). Sabotaged (the run ignoring the seed): red),

- statistiche_test.gd (script, headless, 2026-11-25, reworked 2026-11-26: the end-of-run summary
  carries the time as m:ss, the "Keys found" line and every counter, WITHOUT the seed (RIEPILOGO);
  `scopri_in` marks found only a key written in full, the bare code is not enough (TROVATE); on a
  win the keys line is absent (VITTORIA_SENZA_CHIAVI); `pulsante_seme()` shows the seed and, once
  pressed, the text changes to "copied" (SEME); a new run resets stats, found keys and time
  (AZZERA); every STATS_* line exists in EN and IT (LINGUE)); minacce_stanza_test checks
  `statistiche["evitate"] >= 3` (Jester, HaloMan, Ghosty driven away; STATISTICHE_NEMICI);
  browser_e2e adds CHIAVE_TROVATA_APRENDO (a visible key is found on page load) and
  SORGENTE_NON_TROVATA_APRENDO (a source-only key is NOT found by just loading the page),

- visualizzatore_layout_test.tscn/.gd (WINDOWED, 2026-11-25: the photo viewer never cuts its
  controls - at the opening size every slider and "Reimposta" are whole (APERTURA_TUTTO_VISIBILE);
  in a 560x340 window the scroll bar appears, nothing sticks out sideways and scrolling down
  shows "Reimposta" whole (PICCOLA_SI_SCORRE). Sabotaged (scroll bar never shown): red.
  Saves user://visualizzatore_apertura.png and visualizzatore_piccolo.png),

- photo_chain_test.tscn/.gd (the code must survive the REAL chain: viewer window -> OS screen ->
  game window + CRT. Windowed, reworked 2026-11-27, checks on the real screen: at rest 0 pixels
  of code; the right slider at 40% of its side = less than full (GRADUALE); at the end readable.
  Measured with "detail up": rest 0 px, 40% 1764 px / 170 levels, end 1660 px / 188 levels)),

- Removed 2026-11-27 with the watermark route: photo_reveal_test, photo_banda_scan,
  photo_look_check (band-pass measurements and the by-eye strip; superseded by photo_lab).

- minacce_stanza_test.tscn/.gd (WINDOWED. The ROOM THREATS in the
  real room with the real ThreatDirector, its clock run by the test
  and deaths recorded instead of ending the run
  (solo_annota_morte): the torch is held (on while pressed, off on
  release, drains lit, recharges off, empty -> off and no instant
  relight, never inside the PC); the Jester leaves only if HELD in
  the light for 1-2 s, different each peek, comes back out and the
  clock resumes if let go early, light on the wrong zone does
  nothing, left alone he kills; he also peeks from the WINDOW,
  outside the wall; HaloMan only with the PC on, lighting him
  KILLS (light on the other side does not), looking back at him
  after turning away KILLS (HALO_NON_RIGUARDARLO), powering off sends him
  away, left alone he kills, never
  together with the Jester; Ghosty advances unwatched (also
  inside the PC) and faster when watched without light
  (GHOSTY_AVANZA_E_CORRE_SE_GUARDATO), vanishes at the light when
  facing him (and comes back after a pause), the in-PC tell only
  when he is close, and he never strikes during a peek but does
  right after. Section 6 `_prova_ritmo()` (2026-11-26, pacing rework),
  run right after the torch test with NO key yet: SOLO_JESTER_SENZA_CHIAVI
  (only the Jester while locked), GUARDARE_SCARICA (facing a side drains
  its pressure), NIENTE_AFFACCIO_DOVE_GUARDI (no peek, no death and
  pressure < 0.99 on the faced side - the pressure check is needed because
  a peek left to expire in 20 s would end before the check),
  AFFACCIO_DAL_LATO_PIENO (the peek comes from the full side),
  PAUSA_DOPO_AFFACCIO (CALM_TIME safe after one), CHIAVI_ACCELERANO
  (keys raise the speed), GHOSTY_PARTE_ALLA_PRIMA_CHIAVE; then it unlocks
  with GameManager.scopri_in(key_label(1)) for the rest. The `_affaccio`
  helper and `_prova_ghosty` reset the pressures so no natural peek
  interferes. All sabotaged once and seen red. Earlier sabotages: the Jester gone at a flash, the torch
  sending HaloMan away, lighting HaloMan harmless, Ghosty frozen
  while watched, Ghosty
  striking during a peek - all red. Saves jester_finestra,
  halo_corridoio and ghosty_dietro .png under user://),

- ascii_check.tscn/.gd (dev tool, WINDOWED: the ASCII ghosts -
  child, eyes (the default types), or the types after "--" - in the real room
  inside the PC. Since 2026-11-28 it shoots only the REAL ghost (no
  false alarms exist): just appeared and grown at 8 s ->
  user://ascii_<type>.png (through the CRT), _os.png (the OS screen)
  and _vero.png, plus the setup and step times; 2026-11-28: it is the
  tool that measured the eyes' corner-sampling optimization - two pairs
  ~26 -> ~8 ms per recomposition; the child, since it became the
  owner's drawing (bambino_arte.gd, drawn once), has setup ~2 ms and
  no step cost - the old procedural child was ~14 ms per step),

- finestra_check.tscn/.gd (dev tool, WINDOWED: the real room
  with threats off, photographed looking LEFT and straight ahead ->
  user://finestra_sinistra.png / finestra_centro.png, to judge the
  placeholder window by eye),

- stanza_check.tscn/.gd (dev tool, WINDOWED, 2026-10-22: the real room
  (room.tscn) with threats off, photographed from the four views as
  the player sees it (centro, sinistra, destra, dietro) ->
  user://stanza_<vista>.png, and again with the ambient light raised
  (1.2) -> user://stanza_<vista>_luce.png, plus user://stanza_alto_luce.png
  from above. To judge the furniture and walls by eye; no asserts.
  2026-10-23: also user://stanza_spot_destra.png, the right view with a
  red unshaded capsule (1.8 m) on every "enemy_spots" marker, to check by
  eye that every peek spot is visible from the seat),

- crt_look_check.tscn/.gd (dev tool, WINDOWED: the REAL room, into
  the PC, and photos of what the player sees - full view, a x4
  zoom, the room with the 3D monitor - plus three numbers: the
  scanline profile on flat desktop (a moire shows up as the
  per-row swing VARYING along the band), the contrast of three
  texts (P95-P5: white on blue, black on white, black on grey) and
  the 3D monitor's colour against what the OS draws. Run it twice:
  plain (1280x720, the default window) and with --resolution
  1920x1080. It waits for the room's 1 s opening fade: its first
  run photographed mid-fade and "found" the monitor at a third of
  its brightness, pure white measuring 94/255),

- cartella_segreta_test.tscn/.gd (WINDOWED - it reads pixels. The
  WIN CONDITION, which had no test at all, and its guasto: one
  field per key; the guasto is not the warning's shader and stays
  around the dialog - in the PIXELS too: during a trail 0 pixels
  change outside its rect while the margin shows the copies; after
  a burst EVERYTHING is back (title, shader parameters, panel
  position after the shake, the dimmed veil, and the pixels: 0
  differing from rest); typing with real key events works and the
  text is never touched; the rejection shows the TRANSLATED error,
  is visibly red and leaves the codes as typed; the subliminal line
  is translated and vanishes; no burst over MAX_RAFFICA; bursts
  more frequent with time; the right codes WIN and the guasto dies
  with the dialog, Cancel included; the new lines exist in every
  language),

- icone_check.tscn/.gd (dev tool, WINDOWED: EVERY OSIcon kind at
  48/24/16 px with its name, on the desktop teal, the window grey
  and white, x2 without smoothing -> user://icone.png - the sheet
  to judge whether the icons look like one series. "-- zoom a,b"
  = just those at 16-48 px x4 (user://icone_zoom.png); "-- web" =
  the network icon at 16-64 px plus the real desktop with the
  browser open (user://icona_web.png, icona_web_desktop.png).
  Add a new icon kind to its TIPI list; since 2026-11-20 the list includes
  "shutdown" and it shows the PNG icons from assets/icons),

- glitch_look_check.tscn/.gd (dev tool, WINDOWED: a CONTACT SHEET
  of 16 frames of the secret-folder guasto in the real room
  through the CRT - a glitch is judged over time, one photo
  misses the burst - with the burst state and the title printed
  per frame; "-- sbagliato" films the rejection instead),

- debug_panel_test.tscn/.gd (the F12 keys panel must follow the run:
  no panel in the menu, fresh data on restart, closed on death;
  real F11 toggles ONLY the room threats and F8 ONLY the PC ones,
  both shown in the panel; and the panel stays ENGLISH over 6
  seeds x both game languages - no word of the old Italian notes.
  Sabotaged by putting one Italian note back: red. Plus the BUTTONS:
  PULSANTI_PER_TUTTO (2026-11-28): one REAL per ghost plus "Nuisance:
  darkness" and the switch "Ghost above windows: ON" (default is ON since 2026-11-28) (no FALSE
  buttons any more), one for every virus,
  none takes the focus, outside the room a button answers "refused:
  not in the room" (FUORI_STANZA_RISPONDE presses "bambino"), and "-" collapses the panel to the keys while it
  stays on the right edge. Since the 2026-11-28 redesign the threat
  switches are read from the switch BUTTON texts ("Room threats: OFF",
  "PC threats: ON/OFF") instead of the old "room threats OFF" label text,
  and the keys from the first key label instead of "KEYS". The buttons
  in the REAL room are in virus_test, section 4b),

- boot_test.tscn/.gd (the 3-stage PC boot: stage order, keys and
  clicks must NOT skip it, and a power-off mid-boot must cancel the
  chain; also saves a screenshot of each stage under user:// -
  windowed),

- selection_ghost.gd (SubViewport selection gate, windowed),

- pause_test.tscn/.gd (P pauses: it instances the real room and
  pushes keys through Input.parse_input_event, so it tests the
  wiring and not the functions - and it pins the case that makes the
  key usable at all: with the focus in an OS text field, "p" must
  type, not pause. Saves a screenshot under user:// - windowed),

- page_load_test.tscn/.gd (the per-page loading wait: the veil must
  cover the page and take the mouse, the status bar must name the
  domain and count the SAME KB the wiki lists, the progress bar must
  fill, the wait must be short AND random (4 loads of one page must
  not all be equal), "stop" must reveal at once, and navigating
  mid-load must not leave the veil hanging - headless),

- web_key_inject.tscn/.gd (the web keys' POSITION over 60 seeds -
  everything below holds for EACH of the two, plus: always two
  DIFFERENT sites, all four mode pairs show up; a carrier is any page
  of a site of the run. The old PRIMA_CHIAVE_INVARIATA (8 pinned seeds)
  was dropped on 2026-10-19: the catalog grows in batches and every
  new site changes every seed's draw - RIPRODUCIBILE is what keeps
  "same seed, same run". Sabotaged: both on one site, the second never
  injected - red;
  headless: the declared mode must hold — visible => readable on
  screen, source-only => absent from the render but present in the
  HTML; the page must render IDENTICALLY apart from what was added
  (prefix/suffix diff on the compiled BBCode); position stable across
  reloads, reproducible from the seed, and VARIED — all 10 kinds show
  up, ~52 distinct spots over 60 seeds),

- browser_chrome_test.tscn/.gd (the browser's CHROME: the menu
  bar opens real dropdowns, every dropdown has working AND disabled
  items, "Preferiti" lists the run's sites and navigates,
  back/forward/stop reflect the real state, and no enabled button
  is left without a callback - headless),

- taskbar_test.tscn/.gd (the taskbar like Win95: one window must
  NOT fill the bar, buttons shrink together as windows pile up,
  never below the minimum, and past that the spinner appears and
  scrolls them - plus, at every count, the shown buttons must fit
  INSIDE the bar, which is the "they run off the screen" half of
  the report). Section 6 (_prova_volume, 2026-10-23): the tray speaker icon exists,
  its popup opens above the taskbar, Mute really mutes bus "PC" and swaps the icon to
  "speaker_muto", the slider sets the volume, a click outside closes the popup),

- finestre_contorno_test.tscn/.gd (WINDOWED - it reads pixels.
  The Win95 DRAG OUTLINE: while the bottom edge is being pulled the
  window must NOT change size, the outline must promise the right
  geometry and the release must land EXACTLY there - if the two
  differed the outline would be a lie. The outline must be
  TRATTEGGIATO in the pixels, with ink and alternations measured
  SEPARATELY, or a pattern gone solid would be reported as "nothing
  drawn", a different defect (both sabotaged). And it must survive
  the DOWNSCALE: the image is actually reduced to 2/3, as the game
  does before the CRT, and the border must still oscillate - 1.00
  with 2 px blocks against 0.25 with 1 px, which is what makes the
  block size a measurement instead of a claim in a comment. Plus:
  the outline never promises a geometry outside the screen, the
  layer sits above the windows and ignores the mouse, and BOTH
  switches are flipped for real),

- finestre_confine_test.tscn/.gd (windows must stay INSIDE the
  4:3 screen: dragged past any of the four borders they stop at the
  border - at the bottom that means ABOVE the taskbar, since under
  it a window is just as gone - resizing an edge stops there too
  while the opposite edge must NOT move, one bigger than the screen
  sticks to the top-left, and maximize still fills exactly that
  area. The drags are REAL events pushed into the SubViewport, not
  calls to the internals, or it would test the arithmetic instead
  of the behaviour - headless),

- rinomina_test.tscn/.gd (WINDOWED - the system clipboard does not
  exist headless. RENAME through the REAL path: the room, inside
  the PC, keys pushed into the real input queue so they cross
  player.gd. The case it exists for, end to end: F2 on the folder
  holding the run key, only the code selected, CTRL+C puts it on
  the clipboard, ESC cancels WITHOUT leaving the PC, and CTRL+V in
  row 1 of the secret dialog pastes exactly that code (it starts
  from the first seed >= 8080 where key 1 is a FOLDER, since it is
  one only half the time; the clipboard is polled for a few frames,
  Windows updates it late now and then). Plus: Enter
  applies and the icon stays selected under the new name, a "p"
  typed in the box is a letter and not the pause, banned
  characters vanish while typing, a duplicate name (case-
  insensitive) is refused with a dialog that ESC closes while
  staying in the PC, an empty name changes nothing, a click
  outside confirms, the protected things are refused in the rule,
  in the menu (grey) and on F2 - and the Desktop is still found
  afterwards - the desktop has its own Rename and F2, plain ESC
  still leaves the PC, and the new strings exist in both
  languages),

- virus_test.tscn/.gd (WINDOWED - it reads pixels. The three PC
  VIRUSES in the real room with the real VirusDirector; the Jester
  is stopped and the test runs the virus clock itself (avanza), so
  minutes pass in a loop. Pacing: none before PRIMO_VIRUS, none
  with the player in the room or just back in, none over a
  dialog, F8 freezes the clock (F11 does not), the pause after one is inside
  PAUSA_MIN..MAX, never the same twice in a row and all three come
  up (MORTALE_ASPETTA_LA_CHIAVE, 2026-11-26: 300 draws with no key
  found never give "mortale"; the test then unlocks before
  MAI_DUE_UGUALI / TUTTI_E_TRE; sabotaged, red). LETHAL: it carries an apparition that stays and grows, the
  Jester does not peek meanwhile, and powering off saves from BOTH
  Start > Shut down and the case button (no death, ghost gone). YouAreStupid: the burst opens with the translated
  title and taskbar buttons, the bouncers move and never leave the
  screen, it CANNOT BE IGNORED (always above a clicked normal
  window, three title buttons but "minimize" disabled - a real
  click on it and the taskbar button both leave it up, while a
  normal window keeps its own - focus taken
  from Notepad, more arrive when left alone), X_PIU_GRANDE (a click a few px
  outside the X still closes), the X closes a window
  that is MOVING (press, half a second at 500 px/s, release on the
  same spot), closing spawns more but never past the caps, it ENDS,
  and power-off closes it for good. BLUE SCREEN: on top, blue IN
  THE PIXELS (the check that caught the anchoring bug - see §7),
  eats clicks AND keys (none closes it), shows a translated
  countdown that goes down, ESC through player.gd leaves the PC
  while it carries on, and when it runs out the PC REBOOTS BY
  ITSELF: every window closed, black first, then the BIOS, then
  the login; the real F9 opens it; no placeholder or key-shaped
  text. Plus: stop() on win,
  both languages, the "virus" death lines; the APPARITIONS (section 1b,
  rewritten 2026-11-28 after the ghost rework). NIENTE_TOLTI: no
  lampeggio / scritte / sangue / tremito / orologio in TIPI,
  FANTASMI == [bambino, occhi], PESI aligned with FANTASMI, "buio" is
  not a ghost. Per ghost AND per placement (SFONDO = wallpaper, SOPRA =
  above the windows, via GameManager.fantasma_sopra_finestre):
  APPARE_<T>_<DOVE> (it shows IN THE PIXELS), STRATO_<T>_<DOVE> (the
  layer sits in the right place), IL_VERO_RESTA_<T>_<DOVE> (the ghost
  is still there, same type, later). The nuisance: APPARE_BUIO and
  SPARISCE_BUIO (it vanishes COMPLETELY, no layer left). The darkness covers the WHOLE
  screen - the taskbar, and the Start menu and the Shut down dialog
  opened AFTER it, darker in the pixels, mouse ignored
  (BUIO_TUTTO_LO_SCHERMO) - and flickers like a dying bulb: never
  brighter than its usual, drops nearly to black, SMOOTH (no step
  over 0.25 between frames), never more than 3 drops in any second
  (BUIO_LAMPADINA) - sabotaged (a plain desktop child, a light with no
  inertia): red. The red flashing and the typed line are gone on
  purpose (2026-11-27, with the SCRITTA_DIGITATA / SCRITTA_SENZA_FONDO
  checks and VIRUS_SCRITTA_1 in the LINGUE check), and in 2026-11-28
  blood, shaking windows and the clock too: SANGUE_VARIO, the
  STESSA_PARTENZA_* checks, APPARE / SPARISCE / PICCOLA for the old
  types, the clock checks and the helpers _orologio_giusto,
  _strati_sotto_le_icone, _nomi_veri, _scuri_in were removed with
  them. The child is the owner's drawing (2026-11-28,
  BambinoArte): BAMBINO_NERO (a trouser leg of the drawing, rows 90-108
  cols 24-40 via punto_arte, is dark on screen), BAMBINO_SENZA_ALONE (the
  empty shirt area, rows 36-46 cols 35-60, still shows the wallpaper: no
  dark background), BAMBINO_DISEGNO (>= 100 rows, only " .:-=+*#%@",
  contains '@') and BAMBINO_DONDOLA (the node transform changes over
  time and the drawing's four corners stay on screen above the
  taskbar). BAMBINO_DETTAGLI and BAMBINO_ASCII were removed (they
  proved the procedural child). Helpers: _si_vede_li samples along
  the rope column of the drawing (>= 35% of sampled rows differ from
  the wallpaper); _quanti_scuri / _quanta_carta replace
  _carta_fra_le_lettere. The eyes are white AND dark characters and
  the pupil follows where they look and hides when they blink
  (OCCHI_REALISTICI) - sabotaged (no recomposing,
  the dark pool back, tone = coverage, a pupil that does not
  follow): red. Power-off removes the ghost (no Apparizione layer
  left). The director: REGISTA_FASTIDIO (a nuisance starts, always
  "buio"), FASTIDIO_FINISCE (it ends by itself and schedules the next
  in FASTIDIO_MIN..MAX), DOPO_FASTIDIO_ASPETTA (the real virus waits
  DOPO_FASTIDIO), MAI_SOPRA_UN_VIRUS, SHIFT_F9_FASTIDIO (sabotaged: a
  nuisance lasting too long, a ghost vanishing - red); and LAST, because it
  ends the run, the lethal one left alone KILLS with cause
  "virus". Sabotaged: virus clock counting in the room, no caps on
  YouAreStupid, power-off not saving, a moving window not freezing
  under a held X, normal windows rising above the virus,
  minimizing allowed, no insistence, no focus theft, and on the
  blue screen a key that closes it, a countdown that never ends,
  ESC held by the OS - all red. THE DEBUG PANEL in the real room
  (4b): PANNELLO_OGNI_APPARIZIONE presses the one REAL button per
  ghost plus "Nuisance: darkness", each starts exactly that
  apparition, and "Stop current" removes it (STOP_PULISCE: no
  Apparizione* node left); PANNELLO_FANTASMA_SOPRA (the "Ghost above
  windows" switch: the test presses "Ghost above windows: ON" then "OFF" and
checks it starts TRUE, flips to false and comes back to true; the placement
loop of the test resets fantasma_sopra_finestre to TRUE afterwards);
  PANNELLO_DICE_PERCHE uses "bambino"; YouAreStupid and the blue screen start
  and stop, a refusal says why (PC threats off), the switch works,
  the Jester peeks and goes away on command, and a REAL click inside
  the PC on a panel button over a window does NOT reach that window
  (sabotaged by removing player.gd's guard: red). Saves
  virus_fantasma_<tipo>, virus_fastidio_buio, virus_stupido,
  virus_blu and debug_pannello .png under user:// to look at),

- os_finestre_test.tscn/.gd (window focus and input: a MINIMISED
  window must stop taking input - with the browser minimised, a
  right click where the page had been must open the DESKTOP menu,
  and it clicks exactly on the remembered page centre, since
  anywhere else the browser would not have stolen it and the test
  would prove nothing; minimising the FRONT window must hand focus
  to the one behind, which must then answer a right click with no
  left click first; and with two windows visible, a right click on
  the inactive one must activate it AND open its menu in one go),

- browser_e2e.tscn/.gd (real browser + real pages + key, windowed). 2026-10-25, VIEW SOURCE: the
  browser's `os` is a `FintoOS` (a Control with only `open_app`, which really launches a
  `NotepadApp` and records what was opened). New checks: SORGENTE_NEL_BLOCCO_NOTE (exactly one
  "notepad" opened, file name `index[1].htm`, the Notepad's text == the served `_html_text`),
  SORGENTE_FONT_FISSO (the Notepad text font is `Win95.font_pagina("mono_b")`, a FontFile with
  antialiasing NONE), SORGENTE_NON_DURANTE_IL_CARICAMENTO (with `attesa_scala = 1.0` and the
  page still loading, pressing "Origine" opens nothing). SORGENTE_MOSTRA_CHIAVE and
  SORGENTE_MOSTRA_<tipo>_<seed> (the key shows in the source) now read the text of the Notepad
  that was opened. The old checks on the in-browser inspector's snapshots were dropped with the
  inspector. Sabotages: not recorded, none was run for these entries when they were written.
  Earlier, 2026-10-25: its address check
  accepts `.edu` domains too (TLD list it, com, net, org, edu), since the new `prof` site is at www.lakeland.edu/~wbrandt. 2026-10-23: the site
  balena became treno (check TRENO, was the balena one: treno/thoughts and treno/update).
  The same rename in browser_chrome_test (treno/index), page_load_test (four openings of
  treno/index), siti_catalogo_test (the address cases `www.webnet.it/~trenoperso...`) and
  the siti_check sample pages.
  2026-10-24: its banner check now loads the FIXED fixture tests/pagine_prova/tabelle.html.
  FIXTURES FOLDER tests/pagine_prova/: tabelle.html (the old forum index: tables, links,
  coloured rows) and paragrafi.html (the old newspaper article: plain paragraphs on a light
  background). WHY: browser_click_test and browser_e2e find click points by pixel colour; a
  restyled live site broke them without any browser bug, so they must not read live sites.
  browser_click_test uses TABELLE / PARAGRAFI, picks the link point at the CENTRE of the longest
  blue run, and its _reset waits (attendi_caricamento) for any loading started by a previous
  link click, or the loading veil swallowed the next click.
  NOTE for browser_click_test: finding "a point on a glyph" from
  the pixels is where this test kept breaking when the chrome grew,
  and each fix is a different trap. It locates a glyph by LOCAL
  CONTRAST (not by differing from the page background, or a coloured
  cell passes as text), and additionally demands: at least 3 SEPARATE
  strokes on the row (a row crossing a cell or banner BORDER has
  contrast on every pixel, and the cursor is rightly an arrow on a
  line); the pixel with the STRONGEST contrast of the row, i.e. a
  stroke centre (the median match could sit 1-2 px beside a letter,
  where the text mask still says "text" but a double click finds no
  word); and a NEUTRAL colour (links are blue, and a first click on a
  link navigates, so the second click had nothing left to select).
  Offsets are counted from the page's real top ("salta" = pixels
  INSIDE the page), never as screen coordinates - two hardcoded
  heights broke when the chrome grew.

