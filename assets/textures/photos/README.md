# Foto del puzzle immagine

Questa cartella e' solo locale (non va su git). Il gioco rileva da solo le foto
(`.png`, `.jpg`, `.jpeg`, `.webp`, `.bmp`) e a ogni partita ne sceglie 3-4 per la cartella
**Immagini** del PC. Se la cartella e' vuota usa foto procedurali di ripiego.

**Ora va bene qualunque foto.** I vecchi requisiti (1600 px, zona tranquilla, JPEG di qualita')
non servono piu'. Non scrivere il codice nella foto: la chiave cambia a ogni partita e la
mette il gioco.

## Come si nasconde la chiave 4

A ogni partita si sorteggia una via (50/50):

- **nel FILE**: il codice e' nei byte come commento JPEG, si trova aprendo la foto col Blocco note;
- **nei PIXEL**: la partita ha una **ricetta segreta**: UN cursore del visualizzatore e UN verso
  (per esempio "luminosita' in su" o "nitidezza in su"). A riposo la scritta non c'e' proprio;
  spingendo quel cursore dal valore iniziale verso il fondo, nel verso giusto, compare piano
  piano. Il verso sbagliato o un altro cursore da soli non fanno niente. Ripiego: se si
  spostano molto tre cursori o piu', la scritta compare comunque. Nessun suggerimento per il
  giocatore.

## Provarla dal vivo

Apri `tests/photo_lab.tscn` (finestra, non headless): scegli la foto e il seme della ricetta,
usa "Show the solution" (spinge il cursore giusto in fondo), sposta/ruota la scritta e regola
dal vivo le soglie (DIR_INIZIO, DIR_PIENO, TOT_INIZIO, TOT_PIENO), la forza e l'opacita'; mostra
la ricetta e la percentuale di rivelazione. Le costanti stanno in `scripts/os/app_image_viewer.gd`.

## Crediti e licenze

Autore, licenza e link di ogni foto sono in `CREDITI.md` (qui accanto). Le foto CC BY vanno
citate nei crediti del gioco. `thisisjustme.jpg`: fonte da verificare con TinEye prima del
rilascio. Le foto senza licenza (her, mycity, themasks, sun_person) sono in `_foto_rimosse/`
(ignorata da git e da Godot).

I file vengono importati da Godot al primo avvio dell'editor (o con `--import`).
