# Robot pompiere con agenti Jason

Simulazione ad agenti BDI con due robot in una casa in fiamme:

- **Alice** prende l'estintore e spegne i fuochi, anche quelli che nascono durante la missione o che le segnala Bob;
- **Bob** cerca la persona, prende il kit di pronto soccorso e glielo porta.

Gli agenti sono scritti in AgentSpeak con [Jason](https://jason-lang.github.io/), l'ambiente e la finestra in Java.

## Avvio

Serve solo un JDK (provato con Java 21): Gradle si scarica da solo la prima volta.

```bash
cd bin/app1
.\gradlew.bat run        # Windows
sh ./gradlew run         # Linux e macOS
```

Si aprono la griglia della casa e la console degli agenti. La prima volta serve Internet, per scaricare Gradle e Jason.

Gli agenti si scrivono con `.send(..., tell, ...)`:

| Messaggio | Da | A | Significato |
|---|---|---|---|
| `fire_found(X,Y)` | Bob | Alice | Ho trovato un fuoco |
| `fire_confirmation(X,Y)` | Alice | Bob | Segnalazione ricevuta, vado a spegnerlo |
| `destination_reached(person)` | Bob | Alice | Ho portato il kit alla persona |
| `where_are_you` | Bob | Alice | Dove sei? |
| `my_position(X,Y)` | Alice | Bob | Sono qui |

| File in `bin/app1` | Contenuto |
|---|---|
| `src/agt/bob.asl`, `src/agt/alice.asl` | Comportamento dei due agenti |
| `HouseModel.java` | Griglia, fuochi, movimenti e percorsi |
| `HouseEnv.java` | Azioni e percezioni degli agenti |
| `HouseView.java` | Disegno della casa |
| `app1.mas2j` | Configurazione del sistema |

Lo stesso scenario in 3D, con apprendimento per rinforzo, è in [Progetto-Robot-Pompiere](https://github.com/GiuseppeGiuliani19/Progetto-Robot-Pompiere).
