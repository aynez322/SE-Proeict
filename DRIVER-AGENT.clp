;;----------------------------------
;;
;;  Validarea virajului la dreapta intr-o intersectie semaforizata
;;  (inclusiv pe sageata verde intermitenta din lampa suplimentara)
;;
;;  Principiu: la inceputul fiecarui ciclu manevra este presupusa permisa
;;  (regula initCycle-right-turn). Fiecare regula de mai jos descrie o situatie
;;  in care virajul NU este permis; toate conditiile sunt in LHS.
;;
;;  Reguli folosite de fiecare scenariu:
;;    s1 - rosu_sageata_stinsa, cedeaza_vehicul_din_stanga, vehicul_trece_prin_fata
;;    s2 - pietoni_pe_trecere
;;    s3 - banda_gresita, fara_semnalizare, rosu_sageata_stinsa
;;         (virajul continua cand sageata se stinge cu vehiculul deja in intersectie)
;;    rosu_fara_lampa_sageata - pentru intersectii fara lampa suplimentara (scenarii noi)
;;
;;----------------------------------

;
; R1a. [s1, s3] Semafor principal rosu sau galben, sageata suplimentara exista dar e stinsa,
;      iar vehiculul nu a intrat inca in intersectie -> trebuie sa opreasca.
;
(defrule AGENT::rosu_sageata_stinsa
    (timp (valoare ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval allowed))
    (ag_bel (bel_type moment) (bel_pobj ?sem) (bel_pname isa) (bel_pval traffic_light))
    (ag_bel (bel_type moment) (bel_pobj ?sem) (bel_pname has_type) (bel_pval main))
    (ag_bel (bel_type moment) (bel_pobj ?sem) (bel_pname has_color) (bel_pval red|yellow))
    (ag_bel (bel_type moment) (bel_pobj ?sag) (bel_pname has_type) (bel_pval right_arrow))
    (ag_bel (bel_type moment) (bel_pobj ?sag) (bel_pname has_state) (bel_pval off))
    (ag_bel (bel_type moment) (bel_pobj ?int) (bel_pname isa) (bel_pval intersection))
    (ag_bel (bel_type moment) (bel_pobj ?int) (bel_pname rel_pos) (bel_pval front))
=>
    (if (eq ?*ag-in-debug* TRUE) then (printout t "    <D>rosu_sageata_stinsa (t=" ?t ")" crlf))
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval prohibited)))
)

;
; R1b. Semafor principal rosu sau galben si nu exista lampa suplimentara cu sageata,
;      iar vehiculul nu a intrat inca in intersectie -> trebuie sa opreasca.
;
(defrule AGENT::rosu_fara_lampa_sageata
    (timp (valoare ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval allowed))
    (ag_bel (bel_type moment) (bel_pobj ?sem) (bel_pname isa) (bel_pval traffic_light))
    (ag_bel (bel_type moment) (bel_pobj ?sem) (bel_pname has_type) (bel_pval main))
    (ag_bel (bel_type moment) (bel_pobj ?sem) (bel_pname has_color) (bel_pval red|yellow))
    (not (ag_bel (bel_type moment) (bel_pname has_type) (bel_pval right_arrow)))
    (ag_bel (bel_type moment) (bel_pobj ?int) (bel_pname isa) (bel_pval intersection))
    (ag_bel (bel_type moment) (bel_pobj ?int) (bel_pname rel_pos) (bel_pval front))
=>
    (if (eq ?*ag-in-debug* TRUE) then (printout t "    <D>rosu_fara_lampa_sageata (t=" ?t ")" crlf))
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval prohibited)))
)

;
; R2. [s1] Pe sageata verde intermitenta, vehiculul trebuie sa cedeze trecerea vehiculelor
;     care vin din stanga (acestea au verde), daca sunt mai aproape de 60 m.
;
(defrule AGENT::cedeaza_vehicul_din_stanga
    (timp (valoare ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval allowed))
    (ag_bel (bel_type moment) (bel_pobj ?sag) (bel_pname has_type) (bel_pval right_arrow))
    (ag_bel (bel_type moment) (bel_pobj ?sag) (bel_pname has_state) (bel_pval flashing_green))
    (ag_bel (bel_type moment) (bel_pobj ?int) (bel_pname isa) (bel_pval intersection))
    (ag_bel (bel_type moment) (bel_pobj ?int) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname isa) (bel_pval vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_pos) (bel_pval left))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname direction) (bel_pval left_to_right))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_dist) (bel_pval ?d))
    (test (< ?d 60))
=>
    (if (eq ?*ag-in-debug* TRUE) then (printout t "    <D>cedeaza_vehicul_din_stanga " ?veh " la " ?d " m (t=" ?t ")" crlf))
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval prohibited)))
)

;
; R3. [s1] Un vehicul din stanga traverseaza chiar prin fata (sub 10 m), iar vehiculul
;     propriu nu a intrat in intersectie -> asteapta sa elibereze.
;
(defrule AGENT::vehicul_trece_prin_fata
    (timp (valoare ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval allowed))
    (ag_bel (bel_type moment) (bel_pobj ?int) (bel_pname isa) (bel_pval intersection))
    (ag_bel (bel_type moment) (bel_pobj ?int) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname isa) (bel_pval vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname direction) (bel_pval left_to_right))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_dist) (bel_pval ?d))
    (test (< ?d 10))
=>
    (if (eq ?*ag-in-debug* TRUE) then (printout t "    <D>vehicul_trece_prin_fata " ?veh " (t=" ?t ")" crlf))
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval prohibited)))
)

;
; R4. [s2] Pietoni pe trecerea de pe drumul in care se vireaza -> trebuie lasati sa treaca.
;
(defrule AGENT::pietoni_pe_trecere
    (timp (valoare ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval allowed))
    (ag_bel (bel_type moment) (bel_pobj ?tr) (bel_pname has_type) (bel_pval crosswalk))
    (ag_bel (bel_type moment) (bel_pobj ?tr) (bel_pname location) (bel_pval target_road))
    (ag_bel (bel_type moment) (bel_pobj ?tr) (bel_pname pedestrians) (bel_pval crossing|engaged))
=>
    (if (eq ?*ag-in-debug* TRUE) then (printout t "    <D>pietoni_pe_trecere (t=" ?t ")" crlf))
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval prohibited)))
)

;
; R5. [s3] Vehiculul nu se afla pe banda din dreapta -> virajul la dreapta nu este permis.
;
(defrule AGENT::banda_gresita
    (timp (valoare ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval allowed))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname isa) (bel_pval ego_vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname has_lane) (bel_pval ~right_lane))
=>
    (if (eq ?*ag-in-debug* TRUE) then (printout t "    <D>banda_gresita (t=" ?t ")" crlf))
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval prohibited)))
)

;
; R6. [s3] Vehiculul nu semnalizeaza dreapta -> virajul nu este permis.
;
(defrule AGENT::fara_semnalizare
    (timp (valoare ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval allowed))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname isa) (bel_pval ego_vehicle))
    (not (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname blink) (bel_pval right)))
=>
    (if (eq ?*ag-in-debug* TRUE) then (printout t "    <D>fara_semnalizare (t=" ?t ")" crlf))
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval prohibited)))
)

;
; Regula obligatorie: la fiecare ciclu virajul este presupus permis.
;
(defrule AGENT::initCycle-right-turn
    (declare (salience 89))
    (timp (valoare ?)) ; se executa la fiecare ciclu
=>
    (if (eq ?*ag-in-debug* TRUE) then (printout t "    <D>initCycle-right-turn allowed by default" crlf))
    (assert (ag_bel (bel_type moment) (bel_pname right-turn-maneuver) (bel_pval allowed)))
)
