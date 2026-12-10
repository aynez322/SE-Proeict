;
;----------Modul: MAIN-------------
;
(defmodule MAIN
    ;CLIPS 6.4 (export deftemplate initial-fact)
    (export deftemplate tic)
)

(deftemplate MAIN::tic)

(defglobal ?*main-in-debug* = FALSE)
; (defglobal ?*main-in-debug* = TRUE)
(defglobal ?*ag-tic-in-debug* = FALSE)
; (defglobal ?*ag-tic-in-debug* = TRUE)

; numarul maxim de reguli executate (trebuie sa includa si masurarea timpului la t35)
(defglobal ?*totalNrRules* = 4320) ; s1
; (defglobal ?*totalNrRules* = 3815) ; s2
; (defglobal ?*totalNrRules* = 3800) ; s3
; (defglobal ?*totalNrRules* = 3195) ; s4



;
;----------Modul: PERCEPT-MANAGER-----------
;
(defmodule PERCEPT-MANAGER
 ;CLIPS 6.4 (import MAIN deftemplate initial-fact)
 (import MAIN deftemplate tic)
 (export deftemplate timp)
 (export deftemplate ag_percept)
 (export defglobal perceptsDir) ; folosit de AGENT pentru numele scenariului
)


(defglobal ?*sim-in-debug* = FALSE)
; (defglobal ?*sim-in-debug* = TRUE)
(defglobal ?*percepts-in-debug* = FALSE)
; (defglobal ?*percepts-in-debug* = TRUE)
(defglobal ?*perceptsDir* = "./s1/")
; (defglobal ?*perceptsDir* = "./s2/")
; (defglobal ?*perceptsDir* = "./s3/")
; (defglobal ?*perceptsDir* = "./s4/")


(deftemplate PERCEPT-MANAGER::timp (slot valoare))

(deftemplate PERCEPT-MANAGER::ag_percept
    (slot percept_pname)
    (slot percept_pval)
    (slot percept_pobj))

;
;-------------Modul: DRIVER-AGENT
;
(defmodule AGENT
    ;CLIPS 6.4 (import MAIN deftemplate initial-fact)
    (import PERCEPT-MANAGER deftemplate timp)
    (import PERCEPT-MANAGER deftemplate ag_percept)
    (import PERCEPT-MANAGER defglobal perceptsDir)
)

(defglobal ?*ag-in-debug* = FALSE)
; (defglobal ?*ag-in-debug* = TRUE)
(defglobal ?*ag-percepts-in-debug* = FALSE)
; (defglobal ?*ag-percepts-in-debug* = TRUE)

; (defglobal ?*ag-measure-time* = TRUE)  ; activeaza pentru masuratori
(defglobal ?*ag-measure-time* = FALSE)

(deftemplate ag_bel
    (slot bel_type) ; fluent|moment
    (slot bel_pname) ; proprietatea: right-turn-maneuver | isa | has_type | rel_pos | rel_dist ...
    (slot bel_pval) ; valoarea: allowed|prohibited pentru right-turn-maneuver
    (slot bel_pobj)
)
