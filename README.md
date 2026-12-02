# edenred-wrapper

Fai preparare a Claude gli **ordini di buoni pasto** dal Portale Clienti Edenred (lato
azienda). Claude usa il portale in una finestra del browser che vedi; **niente viene
salvato o inviato finché non premi tu "Approva"**. Funziona con Claude Code e Claude
Desktop su Mac. Wrapper non ufficiale: verifica che il contratto Edenred consenta
l'automazione del portale.

## Inizio (Claude Desktop, scheda Code)

1. Scheda **Code**, apri la tua home e scrivi:
   `clona https://github.com/GabrieleFirriolo/edenred-wrapper in ~/edenred-wrapper`
2. Apri una nuova sessione Code sulla cartella `~/edenred-wrapper` e scrivi `/edenred`:
   Claude installa il necessario, ti chiede l'indirizzo del portale e ti fa fare il primo
   login. Password e OTP li scrivi solo tu, nella finestra del portale.

Con il terminale è lo stesso: `git clone …`, `cd edenred-wrapper && claude`, poi `/edenred`.
Modalità permessi: Manual o Auto, mai Bypass.

## Uso

Apri una sessione Code su `~/edenred-wrapper` e chiedi per esempio *"prepara l'ordine
buoni pasto di dicembre come quello di novembre"*. Prima di ogni salvataggio o invio si
apre la pagina **Approvazioni** con una notifica: controlla e premi **Approva** o
**Rifiuta**. Nel dubbio rifiuta.

**Paga dal tuo browser normale**, non dalla finestra Chromium: il gateway salva in un log
locale il contenuto delle richieste inviate.

## Contenuto

- `gateway/`: browser controllato da Claude con blocco delle richieste ([dettagli](gateway/README.md)).
- `tools/har_struttura.py`: estrae da una registrazione solo i nomi dei campi, senza dati
  (serve per sviluppare in futuro una versione a chiamate dirette).
- `.claude/`: la skill `/edenred` e i permessi che impediscono a Claude Code di leggere le
  sessioni, modificare il blocco o approvare da solo.

Dati locali: `config.env` (niente password) e `~/.edenred-gateway/` (sessione del browser,
registrazioni: non condividerla). Per togliere tutto cancella la cartella e `~/.edenred-gateway`.
