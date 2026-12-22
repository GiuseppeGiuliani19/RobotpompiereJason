//Goal
!start.

// Piano iniziale
@start[atomic]
+!start : true <- 
    .print("Inizia la missione di salvataggio");
    !get_extinguisher.

// Piano per recuperare l'estintore
@get_extinguisher[atomic]    
+!get_extinguisher : not has(alice,extinguisher) <-
    .print("In movimento verso l'estintore");
    move_towards(extinguisher);
    !get_extinguisher.

@has_extinguisher[atomic]    
+!get_extinguisher : has(alice,extinguisher) <-
    .print("Estintore acquisito");
    !handle_first_fire.

// Gestione ricezione posizione di Bob
+agent_position(bob, X, Y) : true <-
    .print("Posizione di Bob attuale: ", X, ", ", Y).

// Gestione del primo fuoco statico
@first_fire[atomic]
+!handle_first_fire : has(alice,extinguisher) & not at(alice,fire1) <-
    .print("In movimento verso il primo fuoco ");
    move_towards(fire1);
    !handle_first_fire.

@reach_first[atomic]
+!handle_first_fire : has(alice,extinguisher) & at(alice,fire1) <-
    extinguish;
    .print("Raggiunto e spento il primo fuoco ");
    +first_fire_extinguished;  // Aggiungiamo questa belief
    !handle_periodic_fires.     // Nuovo nome del piano

// Gestione dei fuochi periodici
@handle_periodic[atomic]
+!handle_periodic_fires : has(alice,extinguisher) <-
    .print("Vedo se si trovano altre fiamme intorno... ");
    .wait(2000);
    .findall(pos(X,Y), periodic_fire(X,Y), Fires);
    .print("Inizio a spegnere i fuochi periodici");
    !visit_periodic_fire(Fires).

@visit_periodic[atomic]
+!visit_periodic_fire([pos(X,Y)|T]) : has(alice,extinguisher) <-
    .print("Mi sposto verso il fuoco in (", X, ",", Y, ")");
    !go_to(X,Y);
    extinguish;
    .print("Fuoco spento in (", X, ",", Y, ")");
    !visit_periodic_fire(T).

+!visit_periodic_fire([]) <-
    !handle_pending_fires.

// Fuochi segnalati da Bob quando Alice non aveva ancora l'estintore
+!handle_pending_fires : pending_fire(X,Y) <-
    .print("Vado al fuoco segnalato in precedenza in (", X, ",", Y, ")");
    !go_to(X,Y);
    extinguish;
    -pending_fire(X,Y);
    !handle_pending_fires.

+!handle_pending_fires <-
    .print("Fuochi spenti");
    +mission_completed. // Alice ha completato la missione

// move_towards fa un solo passo: ripeto finche' non sono arrivata
+!go_to(X,Y) : pos(alice,X,Y).
+!go_to(X,Y) <-
    move_towards(pos(X,Y));
    !go_to(X,Y).

// Gestione percezione di nuovi fuochi
+periodic_fire(X,Y) : has(alice,extinguisher) & not mission_completed <-
    .print("Nuovo fuoco rilevato in (", X, ",", Y, ")").

//Gestione segnalazioni da Bob
@handle_bob_fire[atomic]
+fire_found(X,Y)[source(bob)] : has(alice,extinguisher) <-
    .print("Bob mi ha segnalato un fuoco in posizione (", X, ", ", Y, ")");
    +discovered_fire(X,Y); //si aggiorna la percezione  di Alice
    .send(bob, tell, fire_confirmation(X,Y));
    !handle_discovered_fire(X,Y).

+fire_found(X,Y)[source(bob)] : not has(alice,extinguisher) <-
    .print("Bob segnala un fuoco in (", X, ", ", Y, "): ci vado appena ho l'estintore");
    +pending_fire(X,Y);
    .send(bob, tell, fire_confirmation(X,Y)).

@handle_discovered[atomic]
+!handle_discovered_fire(X,Y) : has(alice,extinguisher) <-
    .print("Mi dirigo verso il fuoco segnalato da Bob in (", X, ", ", Y, ")");
    !go_to(X,Y);
    extinguish;
    .print("Fuoco segnalato da Bob spento in (", X, ", ", Y, ")");
    !handle_periodic_fires.

// Bob ha portato il kit: Alice sa che la persona e' salva
+destination_reached(person)[source(bob)] : true <-
    .print("Bob mi ha detto che la persona è salva");
    +person_saved.

// Bob chiede dove si trova Alice: lei risponde appena ha finito con i fuochi
+where_are_you[source(bob)] : pos(alice,X,Y) <-
    .print("Rispondo a Bob: sono in (", X, ", ", Y, ")");
    .send(bob, tell, my_position(X,Y)).
