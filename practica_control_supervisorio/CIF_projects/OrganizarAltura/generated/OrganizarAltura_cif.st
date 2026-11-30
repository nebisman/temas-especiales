TYPE Arranque_location:
    (Arranque_Esperando, Arranque_Listo);
END_TYPE
TYPE Carga_location:
    (Carga_Apagada, Carga_Encendida);
END_TYPE
TYPE Clase:
    (NINGUNA, BAJA, ALTA);
END_TYPE
TYPE Separador_location:
    (Separador_Quieto, Separador_Izq, Separador_Der);
END_TYPE
TYPE SPallet_location:
    (SPallet_Desconocido, SPallet_Alto, SPallet_Bajo);
END_TYPE
PROGRAM MAIN
VAR
    in_SensorCajaAlta AT %IX100.1 : BOOL;
    in_SensorPallet AT %IX100.2 : BOOL;
    in_SensorSeparador AT %IX100.3 : BOOL;
    in_SensorSaleIzq AT %IX100.5 : BOOL;
    in_SensorSaleDer AT %IX100.7 : BOOL;
    BandaEntrada AT %QX100.0 : BOOL;
    CargarSeparador AT %QX100.1 : BOOL;
    TransferirIzq AT %QX100.3 : BOOL;
    TransferirDer AT %QX100.4 : BOOL;
    BandaIzq AT %QX100.5 : BOOL;
    BandaDer AT %QX100.6 : BOOL;
    Emisor AT %QX100.7 : BOOL;
    RemoverIzq AT %QX101.0 : BOOL;
    RemoverDer AT %QX101.1 : BOOL;
END_VAR
VAR
    ton_Temporizador_t: TON;
    Arranque: Arranque_location;
    SPallet: SPallet_location;
    SAlta: SPallet_location;
    SSeparador: SPallet_location;
    SSaleIzq: SPallet_location;
    SSaleDer: SPallet_location;
    ESP_carga_cargada: BOOL;
    ESP_altura_alta: BOOL;
    ESP_altura_clase: Clase;
    ESP_transferencia_cargada: BOOL;
    ESP_transferencia_llego: BOOL;
    ESP_nueva_caja_salio: BOOL;
    Carga: Carga_location;
    Separador: Separador_location;
    SensorPallet: BOOL;
    SensorCajaAlta: BOOL;
    SensorSeparador: BOOL;
    SensorSaleIzq: BOOL;
    SensorSaleDer: BOOL;
    Temporizador_t: LREAL;
    preset_Temporizador_t: TIME;
    firstRun: BOOL := TRUE;
    loopsExhausted: INT;
END_VAR
VAR_TEMP
    loopCount: DINT;
    b: BOOL;
    curValue: TIME;
    current_Arranque: Arranque_location;
    current_Carga: Carga_location;
    current_Carga_1: Carga_location;
    current_ESP_altura_alta: BOOL;
    current_ESP_altura_alta_1: BOOL;
    current_ESP_altura_clase: Clase;
    current_ESP_altura_clase_1: Clase;
    current_ESP_altura_clase_2: Clase;
    current_ESP_carga_cargada: BOOL;
    current_ESP_carga_cargada_1: BOOL;
    current_ESP_nueva_caja_salio: BOOL;
    current_ESP_nueva_caja_salio_1: BOOL;
    current_ESP_nueva_caja_salio_2: BOOL;
    current_ESP_transferencia_cargada: BOOL;
    current_ESP_transferencia_cargada_1: BOOL;
    current_ESP_transferencia_cargada_2: BOOL;
    current_ESP_transferencia_llego: BOOL;
    current_ESP_transferencia_llego_1: BOOL;
    current_ESP_transferencia_llego_2: BOOL;
    current_ESP_transferencia_llego_3: BOOL;
    current_SAlta: SPallet_location;
    current_SAlta_1: SPallet_location;
    current_SAlta_2: SPallet_location;
    current_SAlta_3: SPallet_location;
    current_SPallet: SPallet_location;
    current_SPallet_1: SPallet_location;
    current_SPallet_2: SPallet_location;
    current_SPallet_3: SPallet_location;
    current_SSaleDer: SPallet_location;
    current_SSaleDer_1: SPallet_location;
    current_SSaleDer_2: SPallet_location;
    current_SSaleDer_3: SPallet_location;
    current_SSaleIzq: SPallet_location;
    current_SSaleIzq_1: SPallet_location;
    current_SSaleIzq_2: SPallet_location;
    current_SSaleIzq_3: SPallet_location;
    current_SSeparador: SPallet_location;
    current_SSeparador_1: SPallet_location;
    current_SSeparador_2: SPallet_location;
    current_SSeparador_3: SPallet_location;
    current_Separador: Separador_location;
    current_Separador_1: Separador_location;
    current_Separador_2: Separador_location;
    current_Separador_3: Separador_location;
    edge_Arranque: BOOL;
    edge_Carga: BOOL;
    edge_ESP_altura: BOOL;
    edge_ESP_carga: BOOL;
    edge_ESP_nueva_caja: BOOL;
    edge_ESP_transferencia: BOOL;
    edge_SAlta: BOOL;
    edge_SPallet: BOOL;
    edge_SSaleDer: BOOL;
    edge_SSaleIzq: BOOL;
    edge_SSeparador: BOOL;
    edge_Sensores: BOOL;
    edge_Separador: BOOL;
    edge_SupervisorStateEvtExcls: BOOL;
    edge_Temporizador: BOOL;
    edge_sup: BOOL;
    eventEnabled: BOOL;
    ifResult: Clase;
    isProgress: BOOL;
    timeOut: BOOL;
END_VAR

(* This file is generated with CIF's PLC code generator from the Eclipse ESCET toolkit.
 *
 * Generator name:    CIF PLC code generator
 * Generator version: 13.0.0.v20260930-072049
 * Generation time:   2026-11-30 16:20:25 COT
 *
 * - - - - - - - - - - - - -
 * This PLC program implements a controller that was designed in the CIF
 * language.
 *
 * For those that do not know the CIF language, this brief explanation relates
 * concepts in the CIF language with known concepts in PLC programming. This
 * makes it easier to understand what is being computed in this PLC program.
 *
 * A CIF model has one or more automata (which work like state machines). All
 * these automata work in parallel.
 * Each automaton has locations (equivalent to states). Like state machines,
 * one of the locations is the "current state". Each location has edges to
 * other locations of the same automaton, thus allowing to change the current
 * state of the state machine by an edge. An edge also  has a guard condition
 * that must be satisfied for the edge to be taken and updates to change the
 * values of variables (like assignments).
 *
 * In CIF, different state machines can be coupled by labeling their edges
 * with the same "event". The most common form of coupling is "synchronizing",
 * which means that all automata  that have the event must take an edge at the
 * same time. Automata coupled with "monitoring" must also synchronize, but
 * only if they have an edge for the event in their current state. In some
 * cases a channel may be used. In such a case, one additional "sender" and
 * one additional "receiver" automaton must be involved, and they may exchange
 * a data value.
 *
 * In CIF there are two kinds of events. Uncontrollable events are events that
 * are caused by received changes from the environment (such as sensor signal
 * changes). Controllable events are performed while computing a control
 * response (such as enabling or disabling an actuator). In a single PLC cycle
 * first the state is updated from the PLC inputs. Then the uncontrollable
 * events are performed as much as possible, followed by performing as many as
 * possible controllable events. Finally, the updated state is written to the
 * PLC outputs.
 * - - - - - - - - - - - - -
 *)

(* An overview of the CIF model automata with their events and variables is written after the main code. *)



(* --- Read PLC inputs. ---------------------------------------------------- *)
(* Read PLC input and write it to input variable "SensorCajaAlta". *)
SensorCajaAlta := in_SensorCajaAlta;
(* Read PLC input and write it to input variable "SensorPallet". *)
SensorPallet := in_SensorPallet;
(* Read PLC input and write it to input variable "SensorSeparador". *)
SensorSeparador := in_SensorSeparador;
(* Read PLC input and write it to input variable "SensorSaleIzq". *)
SensorSaleIzq := in_SensorSaleIzq;
(* Read PLC input and write it to input variable "SensorSaleDer". *)
SensorSaleDer := in_SensorSaleDer;

(* --- Initialize state or update continuous variables. -------------------- *)
IF firstRun THEN
    firstRun := FALSE;
    loopsExhausted := 0;

    (* Initialize the state variables. *)
    (* Initialize current-location variable for automaton "Arranque". *)
    Arranque := Arranque_Esperando;
    (* Initialize current-location variable for automaton "SPallet". *)
    SPallet := SPallet_Desconocido;
    (* Initialize current-location variable for automaton "SAlta". *)
    SAlta := SPallet_Desconocido;
    (* Initialize current-location variable for automaton "SSeparador". *)
    SSeparador := SPallet_Desconocido;
    (* Initialize current-location variable for automaton "SSaleIzq". *)
    SSaleIzq := SPallet_Desconocido;
    (* Initialize current-location variable for automaton "SSaleDer". *)
    SSaleDer := SPallet_Desconocido;
    (* Initialize discrete variable "ESP_carga.cargada". *)
    ESP_carga_cargada := FALSE;
    (* Initialize discrete variable "ESP_altura.alta". *)
    ESP_altura_alta := FALSE;
    (* Initialize discrete variable "ESP_altura.clase". *)
    ESP_altura_clase := NINGUNA;
    (* Initialize discrete variable "ESP_transferencia.cargada". *)
    ESP_transferencia_cargada := FALSE;
    (* Initialize discrete variable "ESP_transferencia.llego". *)
    ESP_transferencia_llego := FALSE;
    (* Initialize discrete variable "ESP_nueva_caja.salio". *)
    ESP_nueva_caja_salio := TRUE;
    (* Initialize current-location variable for automaton "Carga". *)
    Carga := Carga_Apagada;
    (* Initialize current-location variable for automaton "Separador". *)
    Separador := Separador_Quieto;
    (* Initialize continuous variable "Temporizador.t". *)
    Temporizador_t := 1.0;
    (* Reset timer of "Temporizador_t". *)
    preset_Temporizador_t := LREAL_TO_TIME(Temporizador_t * TIME_TO_LREAL(T#1s));
    ton_Temporizador_t(IN := FALSE, PT := preset_Temporizador_t);
    ton_Temporizador_t(IN := TRUE, PT := preset_Temporizador_t);
ELSE
    (* Update remaining time of continuous variable "Temporizador.t". *)
    ton_Temporizador_t(IN := TRUE, PT := preset_Temporizador_t, Q => timeOut, ET => curValue);
    Temporizador_t := SEL(timeOut, MAX(TIME_TO_LREAL(preset_Temporizador_t - curValue) / TIME_TO_LREAL(T#1s), 0.0), 0.0);
END_IF;

(* --- Process uncontrollable events. -------------------------------------- *)
isProgress := TRUE;
(* Perform events until none can be done anymore. *)
(* Track the number of iterations and abort if there are too many. *)
loopCount := 0;
WHILE isProgress AND loopCount < 2 DO
    loopCount := loopCount + 1;
    isProgress := FALSE;

    (*************************************************************
     * Try to perform uncontrollable event "Arranque.u_listo".
     *
     * - Automaton "Arranque" must always synchronize.
     * - Automaton "Temporizador" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "Arranque" to synchronize for event "Arranque.u_listo".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Esperando":
     *   - 1st edge in the location
     ***********)
    IF Arranque = Arranque_Esperando THEN
        edge_Arranque := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "Temporizador" to synchronize for event "Arranque.u_listo".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 1st edge in the location
         ***********)
        IF Temporizador_t <= DINT_TO_LREAL(0) THEN
            edge_Temporizador := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Arranque.u_listo" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_Arranque := Arranque;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "Arranque". *)
        IF edge_Arranque = 0 THEN
            (* Perform assignments of the 1st edge in location "Arranque.Esperando". *)
            (* Perform update of current-location variable for automaton "Arranque". *)
            Arranque := Arranque_Listo;
        END_IF;
        (* Automaton "Temporizador" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SAlta.u_alto0".
     *
     * - Automaton "SAlta" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SAlta" to synchronize for event "SAlta.u_alto0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 1st edge in the location
     ***********)
    b := Arranque = Arranque_Listo;
    IF b THEN
        b := SensorCajaAlta;
    END_IF;
    IF SAlta = SPallet_Desconocido AND b THEN
        edge_SAlta := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SAlta.u_alto0" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SAlta := SAlta;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SAlta". *)
        IF edge_SAlta = 0 THEN
            (* Perform assignments of the 1st edge in location "SAlta.Desconocido". *)
            (* Perform update of current-location variable for automaton "SAlta". *)
            SAlta := SPallet_Alto;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SAlta.u_bajo0".
     *
     * - Automaton "SAlta" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SAlta" to synchronize for event "SAlta.u_bajo0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 2nd edge in the location
     ***********)
    b := Arranque = Arranque_Listo;
    IF b THEN
        b := (NOT SensorCajaAlta);
    END_IF;
    IF SAlta = SPallet_Desconocido AND b THEN
        edge_SAlta := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SAlta.u_bajo0" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SAlta_1 := SAlta;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SAlta". *)
        IF edge_SAlta = 0 THEN
            (* Perform assignments of the 2nd edge in location "SAlta.Desconocido". *)
            (* Perform update of current-location variable for automaton "SAlta". *)
            SAlta := SPallet_Bajo;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "Sensores.u_alta_llega".
     *
     * - Automaton "ESP_altura" must always synchronize.
     * - Automaton "SAlta" must always synchronize.
     * - Automaton "Sensores" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "ESP_altura" to synchronize for event "Sensores.u_alta_llega".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location:
     *   - 1st edge in the location
     ***********)
    IF TRUE THEN
        edge_ESP_altura := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SAlta" to synchronize for event "Sensores.u_alta_llega".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "Bajo":
         *   - 1st edge in the location
         ***********)
        IF SAlta = SPallet_Bajo AND SensorCajaAlta THEN
            edge_SAlta := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "Sensores" to synchronize for event "Sensores.u_alta_llega".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 1st edge in the location
         ***********)
        IF TRUE THEN
            edge_Sensores := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Sensores.u_alta_llega" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_ESP_altura_alta := ESP_altura_alta;
        current_SAlta_2 := SAlta;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "ESP_altura". *)
        IF edge_ESP_altura = 0 THEN
            (* Perform assignments of the 1st edge of automaton "ESP_altura". *)
            (* Perform update of discrete variable "ESP_altura.alta". *)
            ESP_altura_alta := TRUE;
        END_IF;
        (* Perform assignments of automaton "SAlta". *)
        IF edge_SAlta = 0 THEN
            (* Perform assignments of the 1st edge in location "SAlta.Bajo". *)
            (* Perform update of current-location variable for automaton "SAlta". *)
            SAlta := SPallet_Alto;
        END_IF;
        (* Automaton "Sensores" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "Sensores.u_alta_pasa".
     *
     * - Automaton "SAlta" must always synchronize.
     * - Automaton "Sensores" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SAlta" to synchronize for event "Sensores.u_alta_pasa".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Alto":
     *   - 1st edge in the location
     ***********)
    IF SAlta = SPallet_Alto AND (NOT SensorCajaAlta) THEN
        edge_SAlta := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "Sensores" to synchronize for event "Sensores.u_alta_pasa".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 1st edge in the location
         ***********)
        IF TRUE THEN
            edge_Sensores := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Sensores.u_alta_pasa" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SAlta_3 := SAlta;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SAlta". *)
        IF edge_SAlta = 0 THEN
            (* Perform assignments of the 1st edge in location "SAlta.Alto". *)
            (* Perform update of current-location variable for automaton "SAlta". *)
            SAlta := SPallet_Bajo;
        END_IF;
        (* Automaton "Sensores" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "Sensores.u_caja_cargada".
     *
     * - Automaton "ESP_carga" must always synchronize.
     * - Automaton "ESP_transferencia" must always synchronize.
     * - Automaton "Sensores" must always synchronize.
     * - Automaton "SSeparador" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "ESP_carga" to synchronize for event "Sensores.u_caja_cargada".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location:
     *   - 1st edge in the location
     ***********)
    IF TRUE THEN
        edge_ESP_carga := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "ESP_transferencia" to synchronize for event "Sensores.u_caja_cargada".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 1st edge in the location
         ***********)
        IF TRUE THEN
            edge_ESP_transferencia := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "Sensores" to synchronize for event "Sensores.u_caja_cargada".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 1st edge in the location
         ***********)
        IF TRUE THEN
            edge_Sensores := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SSeparador" to synchronize for event "Sensores.u_caja_cargada".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "Bajo":
         *   - 1st edge in the location
         ***********)
        IF SSeparador = SPallet_Bajo AND SensorSeparador THEN
            edge_SSeparador := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Sensores.u_caja_cargada" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_ESP_carga_cargada := ESP_carga_cargada;
        current_ESP_transferencia_cargada := ESP_transferencia_cargada;
        current_SSeparador := SSeparador;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "ESP_carga". *)
        IF edge_ESP_carga = 0 THEN
            (* Perform assignments of the 1st edge of automaton "ESP_carga". *)
            (* Perform update of discrete variable "ESP_carga.cargada". *)
            ESP_carga_cargada := TRUE;
        END_IF;
        (* Perform assignments of automaton "ESP_transferencia". *)
        IF edge_ESP_transferencia = 0 THEN
            (* Perform assignments of the 1st edge of automaton "ESP_transferencia". *)
            (* Perform update of discrete variable "ESP_transferencia.cargada". *)
            ESP_transferencia_cargada := Separador = Separador_Quieto;
        END_IF;
        (* Perform assignments of automaton "SSeparador". *)
        IF edge_SSeparador = 0 THEN
            (* Perform assignments of the 1st edge in location "SSeparador.Bajo". *)
            (* Perform update of current-location variable for automaton "SSeparador". *)
            SSeparador := SPallet_Alto;
        END_IF;
        (* Automaton "Sensores" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "Sensores.u_caja_descargada".
     *
     * - Automaton "Sensores" must always synchronize.
     * - Automaton "SSeparador" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "Sensores" to synchronize for event "Sensores.u_caja_descargada".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location:
     *   - 1st edge in the location
     ***********)
    IF TRUE THEN
        edge_Sensores := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SSeparador" to synchronize for event "Sensores.u_caja_descargada".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "Alto":
         *   - 1st edge in the location
         ***********)
        IF SSeparador = SPallet_Alto AND (NOT SensorSeparador) THEN
            edge_SSeparador := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Sensores.u_caja_descargada" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SSeparador_1 := SSeparador;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SSeparador". *)
        IF edge_SSeparador = 0 THEN
            (* Perform assignments of the 1st edge in location "SSeparador.Alto". *)
            (* Perform update of current-location variable for automaton "SSeparador". *)
            SSeparador := SPallet_Bajo;
        END_IF;
        (* Automaton "Sensores" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "Sensores.u_pallet_llega".
     *
     * - Automaton "Sensores" must always synchronize.
     * - Automaton "SPallet" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "Sensores" to synchronize for event "Sensores.u_pallet_llega".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location:
     *   - 1st edge in the location
     ***********)
    IF TRUE THEN
        edge_Sensores := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SPallet" to synchronize for event "Sensores.u_pallet_llega".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "Bajo":
         *   - 1st edge in the location
         ***********)
        IF SPallet = SPallet_Bajo AND SensorPallet THEN
            edge_SPallet := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Sensores.u_pallet_llega" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SPallet := SPallet;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SPallet". *)
        IF edge_SPallet = 0 THEN
            (* Perform assignments of the 1st edge in location "SPallet.Bajo". *)
            (* Perform update of current-location variable for automaton "SPallet". *)
            SPallet := SPallet_Alto;
        END_IF;
        (* Automaton "Sensores" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "Sensores.u_pallet_pasa".
     *
     * - Automaton "ESP_altura" must always synchronize.
     * - Automaton "Sensores" must always synchronize.
     * - Automaton "SPallet" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "ESP_altura" to synchronize for event "Sensores.u_pallet_pasa".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location:
     *   - 2nd edge in the location
     ***********)
    IF TRUE THEN
        edge_ESP_altura := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "Sensores" to synchronize for event "Sensores.u_pallet_pasa".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 1st edge in the location
         ***********)
        IF TRUE THEN
            edge_Sensores := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SPallet" to synchronize for event "Sensores.u_pallet_pasa".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "Alto":
         *   - 1st edge in the location
         ***********)
        IF SPallet = SPallet_Alto AND (NOT SensorPallet) THEN
            edge_SPallet := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Sensores.u_pallet_pasa" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_ESP_altura_alta_1 := ESP_altura_alta;
        current_ESP_altura_clase := ESP_altura_clase;
        current_SPallet_1 := SPallet;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "ESP_altura". *)
        IF edge_ESP_altura = 0 THEN
            (* Perform assignments of the 2nd edge of automaton "ESP_altura". *)
            (* Perform update of discrete variable "ESP_altura.clase". *)
            IF current_ESP_altura_alta_1 THEN
                ifResult := ALTA;
            ELSE
                ifResult := BAJA;
            END_IF;
            ESP_altura_clase := ifResult;
            (* Perform update of discrete variable "ESP_altura.alta". *)
            ESP_altura_alta := FALSE;
        END_IF;
        (* Perform assignments of automaton "SPallet". *)
        IF edge_SPallet = 0 THEN
            (* Perform assignments of the 1st edge in location "SPallet.Alto". *)
            (* Perform update of current-location variable for automaton "SPallet". *)
            SPallet := SPallet_Bajo;
        END_IF;
        (* Automaton "Sensores" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "Sensores.u_sale_der".
     *
     * - Automaton "ESP_nueva_caja" must always synchronize.
     * - Automaton "ESP_transferencia" must always synchronize.
     * - Automaton "Sensores" must always synchronize.
     * - Automaton "SSaleDer" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "ESP_nueva_caja" to synchronize for event "Sensores.u_sale_der".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location:
     *   - 1st edge in the location
     ***********)
    IF TRUE THEN
        edge_ESP_nueva_caja := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "ESP_transferencia" to synchronize for event "Sensores.u_sale_der".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 3rd edge in the location
         ***********)
        IF TRUE THEN
            edge_ESP_transferencia := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "Sensores" to synchronize for event "Sensores.u_sale_der".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 1st edge in the location
         ***********)
        IF TRUE THEN
            edge_Sensores := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SSaleDer" to synchronize for event "Sensores.u_sale_der".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "Alto":
         *   - 1st edge in the location
         ***********)
        IF SSaleDer = SPallet_Alto AND (NOT SensorSaleDer) THEN
            edge_SSaleDer := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Sensores.u_sale_der" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_ESP_nueva_caja_salio := ESP_nueva_caja_salio;
        current_ESP_transferencia_llego := ESP_transferencia_llego;
        current_SSaleDer := SSaleDer;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "ESP_nueva_caja". *)
        IF edge_ESP_nueva_caja = 0 THEN
            (* Perform assignments of the 1st edge of automaton "ESP_nueva_caja". *)
            (* Perform update of discrete variable "ESP_nueva_caja.salio". *)
            ESP_nueva_caja_salio := TRUE;
        END_IF;
        (* Perform assignments of automaton "ESP_transferencia". *)
        IF edge_ESP_transferencia = 0 THEN
            (* Perform assignments of the 3rd edge of automaton "ESP_transferencia". *)
            (* Perform update of discrete variable "ESP_transferencia.llego". *)
            b := current_ESP_transferencia_llego;
            IF (NOT b) THEN
                b := Separador = Separador_Der;
            END_IF;
            ESP_transferencia_llego := b;
        END_IF;
        (* Perform assignments of automaton "SSaleDer". *)
        IF edge_SSaleDer = 0 THEN
            (* Perform assignments of the 1st edge in location "SSaleDer.Alto". *)
            (* Perform update of current-location variable for automaton "SSaleDer". *)
            SSaleDer := SPallet_Bajo;
        END_IF;
        (* Automaton "Sensores" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "Sensores.u_sale_izq".
     *
     * - Automaton "ESP_nueva_caja" must always synchronize.
     * - Automaton "ESP_transferencia" must always synchronize.
     * - Automaton "Sensores" must always synchronize.
     * - Automaton "SSaleIzq" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "ESP_nueva_caja" to synchronize for event "Sensores.u_sale_izq".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location:
     *   - 1st edge in the location
     ***********)
    IF TRUE THEN
        edge_ESP_nueva_caja := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "ESP_transferencia" to synchronize for event "Sensores.u_sale_izq".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 2nd edge in the location
         ***********)
        IF TRUE THEN
            edge_ESP_transferencia := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "Sensores" to synchronize for event "Sensores.u_sale_izq".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 1st edge in the location
         ***********)
        IF TRUE THEN
            edge_Sensores := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SSaleIzq" to synchronize for event "Sensores.u_sale_izq".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "Alto":
         *   - 1st edge in the location
         ***********)
        IF SSaleIzq = SPallet_Alto AND (NOT SensorSaleIzq) THEN
            edge_SSaleIzq := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Sensores.u_sale_izq" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_ESP_nueva_caja_salio_1 := ESP_nueva_caja_salio;
        current_ESP_transferencia_llego_1 := ESP_transferencia_llego;
        current_SSaleIzq := SSaleIzq;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "ESP_nueva_caja". *)
        IF edge_ESP_nueva_caja = 0 THEN
            (* Perform assignments of the 1st edge of automaton "ESP_nueva_caja". *)
            (* Perform update of discrete variable "ESP_nueva_caja.salio". *)
            ESP_nueva_caja_salio := TRUE;
        END_IF;
        (* Perform assignments of automaton "ESP_transferencia". *)
        IF edge_ESP_transferencia = 0 THEN
            (* Perform assignments of the 2nd edge of automaton "ESP_transferencia". *)
            (* Perform update of discrete variable "ESP_transferencia.llego". *)
            b := current_ESP_transferencia_llego_1;
            IF (NOT b) THEN
                b := Separador = Separador_Izq;
            END_IF;
            ESP_transferencia_llego := b;
        END_IF;
        (* Perform assignments of automaton "SSaleIzq". *)
        IF edge_SSaleIzq = 0 THEN
            (* Perform assignments of the 1st edge in location "SSaleIzq.Alto". *)
            (* Perform update of current-location variable for automaton "SSaleIzq". *)
            SSaleIzq := SPallet_Bajo;
        END_IF;
        (* Automaton "Sensores" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SPallet.u_alto0".
     *
     * - Automaton "SPallet" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SPallet" to synchronize for event "SPallet.u_alto0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 1st edge in the location
     ***********)
    b := Arranque = Arranque_Listo;
    IF b THEN
        b := SensorPallet;
    END_IF;
    IF SPallet = SPallet_Desconocido AND b THEN
        edge_SPallet := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SPallet.u_alto0" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SPallet_2 := SPallet;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SPallet". *)
        IF edge_SPallet = 0 THEN
            (* Perform assignments of the 1st edge in location "SPallet.Desconocido". *)
            (* Perform update of current-location variable for automaton "SPallet". *)
            SPallet := SPallet_Alto;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SPallet.u_bajo0".
     *
     * - Automaton "SPallet" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SPallet" to synchronize for event "SPallet.u_bajo0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 2nd edge in the location
     ***********)
    b := Arranque = Arranque_Listo;
    IF b THEN
        b := (NOT SensorPallet);
    END_IF;
    IF SPallet = SPallet_Desconocido AND b THEN
        edge_SPallet := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SPallet.u_bajo0" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SPallet_3 := SPallet;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SPallet". *)
        IF edge_SPallet = 0 THEN
            (* Perform assignments of the 2nd edge in location "SPallet.Desconocido". *)
            (* Perform update of current-location variable for automaton "SPallet". *)
            SPallet := SPallet_Bajo;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SSaleDer.u_alto0".
     *
     * - Automaton "SSaleDer" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SSaleDer" to synchronize for event "SSaleDer.u_alto0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 1st edge in the location
     ***********)
    b := Arranque = Arranque_Listo;
    IF b THEN
        b := SensorSaleDer;
    END_IF;
    IF SSaleDer = SPallet_Desconocido AND b THEN
        edge_SSaleDer := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SSaleDer.u_alto0" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SSaleDer_1 := SSaleDer;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SSaleDer". *)
        IF edge_SSaleDer = 0 THEN
            (* Perform assignments of the 1st edge in location "SSaleDer.Desconocido". *)
            (* Perform update of current-location variable for automaton "SSaleDer". *)
            SSaleDer := SPallet_Alto;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SSaleDer.u_bajo0".
     *
     * - Automaton "SSaleDer" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SSaleDer" to synchronize for event "SSaleDer.u_bajo0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 2nd edge in the location
     ***********)
    b := Arranque = Arranque_Listo;
    IF b THEN
        b := (NOT SensorSaleDer);
    END_IF;
    IF SSaleDer = SPallet_Desconocido AND b THEN
        edge_SSaleDer := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SSaleDer.u_bajo0" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SSaleDer_2 := SSaleDer;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SSaleDer". *)
        IF edge_SSaleDer = 0 THEN
            (* Perform assignments of the 2nd edge in location "SSaleDer.Desconocido". *)
            (* Perform update of current-location variable for automaton "SSaleDer". *)
            SSaleDer := SPallet_Bajo;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SSaleIzq.u_alto0".
     *
     * - Automaton "SSaleIzq" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SSaleIzq" to synchronize for event "SSaleIzq.u_alto0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 1st edge in the location
     ***********)
    b := Arranque = Arranque_Listo;
    IF b THEN
        b := SensorSaleIzq;
    END_IF;
    IF SSaleIzq = SPallet_Desconocido AND b THEN
        edge_SSaleIzq := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SSaleIzq.u_alto0" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SSaleIzq_1 := SSaleIzq;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SSaleIzq". *)
        IF edge_SSaleIzq = 0 THEN
            (* Perform assignments of the 1st edge in location "SSaleIzq.Desconocido". *)
            (* Perform update of current-location variable for automaton "SSaleIzq". *)
            SSaleIzq := SPallet_Alto;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SSaleIzq.u_bajo0".
     *
     * - Automaton "SSaleIzq" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SSaleIzq" to synchronize for event "SSaleIzq.u_bajo0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 2nd edge in the location
     ***********)
    b := Arranque = Arranque_Listo;
    IF b THEN
        b := (NOT SensorSaleIzq);
    END_IF;
    IF SSaleIzq = SPallet_Desconocido AND b THEN
        edge_SSaleIzq := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SSaleIzq.u_bajo0" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SSaleIzq_2 := SSaleIzq;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SSaleIzq". *)
        IF edge_SSaleIzq = 0 THEN
            (* Perform assignments of the 2nd edge in location "SSaleIzq.Desconocido". *)
            (* Perform update of current-location variable for automaton "SSaleIzq". *)
            SSaleIzq := SPallet_Bajo;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SSeparador.u_alto0".
     *
     * - Automaton "SSeparador" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SSeparador" to synchronize for event "SSeparador.u_alto0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 1st edge in the location
     ***********)
    b := Arranque = Arranque_Listo;
    IF b THEN
        b := SensorSeparador;
    END_IF;
    IF SSeparador = SPallet_Desconocido AND b THEN
        edge_SSeparador := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SSeparador.u_alto0" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SSeparador_2 := SSeparador;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SSeparador". *)
        IF edge_SSeparador = 0 THEN
            (* Perform assignments of the 1st edge in location "SSeparador.Desconocido". *)
            (* Perform update of current-location variable for automaton "SSeparador". *)
            SSeparador := SPallet_Alto;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SSeparador.u_bajo0".
     *
     * - Automaton "SSeparador" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SSeparador" to synchronize for event "SSeparador.u_bajo0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 2nd edge in the location
     ***********)
    b := Arranque = Arranque_Listo;
    IF b THEN
        b := (NOT SensorSeparador);
    END_IF;
    IF SSeparador = SPallet_Desconocido AND b THEN
        edge_SSeparador := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SSeparador.u_bajo0" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SSeparador_3 := SSeparador;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SSeparador". *)
        IF edge_SSeparador = 0 THEN
            (* Perform assignments of the 2nd edge in location "SSeparador.Desconocido". *)
            (* Perform update of current-location variable for automaton "SSeparador". *)
            SSeparador := SPallet_Bajo;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "u_libre_der".
     *
     * - Automaton "SSaleDer" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SSaleDer" to synchronize for event "u_libre_der".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Bajo":
     *   - 1st edge in the location
     ***********)
    IF SSaleDer = SPallet_Bajo AND SensorSaleDer THEN
        edge_SSaleDer := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "u_libre_der" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SSaleDer_3 := SSaleDer;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SSaleDer". *)
        IF edge_SSaleDer = 0 THEN
            (* Perform assignments of the 1st edge in location "SSaleDer.Bajo". *)
            (* Perform update of current-location variable for automaton "SSaleDer". *)
            SSaleDer := SPallet_Alto;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "u_libre_izq".
     *
     * - Automaton "SSaleIzq" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SSaleIzq" to synchronize for event "u_libre_izq".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Bajo":
     *   - 1st edge in the location
     ***********)
    IF SSaleIzq = SPallet_Bajo AND SensorSaleIzq THEN
        edge_SSaleIzq := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "u_libre_izq" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SSaleIzq_3 := SSaleIzq;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SSaleIzq". *)
        IF edge_SSaleIzq = 0 THEN
            (* Perform assignments of the 1st edge in location "SSaleIzq.Bajo". *)
            (* Perform update of current-location variable for automaton "SSaleIzq". *)
            SSaleIzq := SPallet_Alto;
        END_IF;
    END_IF;
END_WHILE;
(* Register the first 9999 aborted loops. *)
IF loopCount >= 2 AND isProgress THEN
    loopsExhausted := MIN(loopsExhausted + 1, 9999);
END_IF;

(* --- Process controllable events. ---------------------------------------- *)
isProgress := TRUE;
(* Perform events until none can be done anymore. *)
(* Track the number of iterations and abort if there are too many. *)
loopCount := 0;
WHILE isProgress AND loopCount < 3 DO
    loopCount := loopCount + 1;
    isProgress := FALSE;

    (*************************************************************
     * Try to perform controllable event "Carga.c_off".
     *
     * - Automaton "Carga" must always synchronize.
     * - Automaton "ESP_carga" must always synchronize.
     * - Automaton "sup" must always synchronize.
     * - Automaton "SupervisorStateEvtExcls" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "Carga" to synchronize for event "Carga.c_off".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Encendida":
     *   - 1st edge in the location
     ***********)
    IF Carga = Carga_Encendida THEN
        edge_Carga := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "ESP_carga" to synchronize for event "Carga.c_off".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 2nd edge in the location
         ***********)
        IF TRUE THEN
            edge_ESP_carga := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "sup" to synchronize for event "Carga.c_off".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 1st edge in the location
         ***********)
        IF TRUE THEN
            edge_sup := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SupervisorStateEvtExcls" to synchronize for event "Carga.c_off".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 2nd edge in the location
         ***********)
        IF ESP_carga_cargada THEN
            edge_SupervisorStateEvtExcls := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Carga.c_off" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_Carga := Carga;
        current_ESP_carga_cargada_1 := ESP_carga_cargada;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "Carga". *)
        IF edge_Carga = 0 THEN
            (* Perform assignments of the 1st edge in location "Carga.Encendida". *)
            (* Perform update of current-location variable for automaton "Carga". *)
            Carga := Carga_Apagada;
        END_IF;
        (* Perform assignments of automaton "ESP_carga". *)
        IF edge_ESP_carga = 0 THEN
            (* Perform assignments of the 2nd edge of automaton "ESP_carga". *)
            (* Perform update of discrete variable "ESP_carga.cargada". *)
            ESP_carga_cargada := FALSE;
        END_IF;
        (* Automaton "sup" has no assignments to perform. *)
        (* Automaton "SupervisorStateEvtExcls" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform controllable event "Carga.c_on".
     *
     * - Automaton "Carga" must always synchronize.
     * - Automaton "ESP_nueva_caja" must always synchronize.
     * - Automaton "sup" must always synchronize.
     * - Automaton "SupervisorStateEvtExcls" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "Carga" to synchronize for event "Carga.c_on".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Apagada":
     *   - 1st edge in the location
     ***********)
    IF Carga = Carga_Apagada THEN
        edge_Carga := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "ESP_nueva_caja" to synchronize for event "Carga.c_on".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 2nd edge in the location
         ***********)
        IF TRUE THEN
            edge_ESP_nueva_caja := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "sup" to synchronize for event "Carga.c_on".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 2nd edge in the location
         ***********)
        IF Separador = Separador_Quieto THEN
            edge_sup := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SupervisorStateEvtExcls" to synchronize for event "Carga.c_on".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 1st edge in the location
         ***********)
        IF Arranque = Arranque_Listo AND ESP_nueva_caja_salio THEN
            edge_SupervisorStateEvtExcls := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Carga.c_on" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_Carga_1 := Carga;
        current_ESP_nueva_caja_salio_2 := ESP_nueva_caja_salio;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "Carga". *)
        IF edge_Carga = 0 THEN
            (* Perform assignments of the 1st edge in location "Carga.Apagada". *)
            (* Perform update of current-location variable for automaton "Carga". *)
            Carga := Carga_Encendida;
        END_IF;
        (* Perform assignments of automaton "ESP_nueva_caja". *)
        IF edge_ESP_nueva_caja = 0 THEN
            (* Perform assignments of the 2nd edge of automaton "ESP_nueva_caja". *)
            (* Perform update of discrete variable "ESP_nueva_caja.salio". *)
            ESP_nueva_caja_salio := FALSE;
        END_IF;
        (* Automaton "sup" has no assignments to perform. *)
        (* Automaton "SupervisorStateEvtExcls" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform controllable event "Separador.c_der_off".
     *
     * - Automaton "ESP_transferencia" must always synchronize.
     * - Automaton "Separador" must always synchronize.
     * - Automaton "sup" must always synchronize.
     * - Automaton "SupervisorStateEvtExcls" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "ESP_transferencia" to synchronize for event "Separador.c_der_off".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location:
     *   - 5th edge in the location
     ***********)
    IF TRUE THEN
        edge_ESP_transferencia := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "Separador" to synchronize for event "Separador.c_der_off".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "Der":
         *   - 1st edge in the location
         ***********)
        IF Separador = Separador_Der THEN
            edge_Separador := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "sup" to synchronize for event "Separador.c_der_off".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 3rd edge in the location
         ***********)
        IF TRUE THEN
            edge_sup := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SupervisorStateEvtExcls" to synchronize for event "Separador.c_der_off".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 6th edge in the location
         ***********)
        IF ESP_transferencia_llego THEN
            edge_SupervisorStateEvtExcls := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Separador.c_der_off" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_ESP_transferencia_llego_2 := ESP_transferencia_llego;
        current_Separador := Separador;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "ESP_transferencia". *)
        IF edge_ESP_transferencia = 0 THEN
            (* Perform assignments of the 5th edge of automaton "ESP_transferencia". *)
            (* Perform update of discrete variable "ESP_transferencia.llego". *)
            ESP_transferencia_llego := FALSE;
        END_IF;
        (* Perform assignments of automaton "Separador". *)
        IF edge_Separador = 0 THEN
            (* Perform assignments of the 1st edge in location "Separador.Der". *)
            (* Perform update of current-location variable for automaton "Separador". *)
            Separador := Separador_Quieto;
        END_IF;
        (* Automaton "sup" has no assignments to perform. *)
        (* Automaton "SupervisorStateEvtExcls" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform controllable event "Separador.c_der_on".
     *
     * - Automaton "ESP_altura" must always synchronize.
     * - Automaton "ESP_transferencia" must always synchronize.
     * - Automaton "Separador" must always synchronize.
     * - Automaton "sup" must always synchronize.
     * - Automaton "SupervisorStateEvtExcls" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "ESP_altura" to synchronize for event "Separador.c_der_on".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location:
     *   - 3rd edge in the location
     ***********)
    IF TRUE THEN
        edge_ESP_altura := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "ESP_transferencia" to synchronize for event "Separador.c_der_on".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 4th edge in the location
         ***********)
        IF TRUE THEN
            edge_ESP_transferencia := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "Separador" to synchronize for event "Separador.c_der_on".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "Quieto":
         *   - 2nd edge in the location
         ***********)
        IF Separador = Separador_Quieto THEN
            edge_Separador := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "sup" to synchronize for event "Separador.c_der_on".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 4th edge in the location
         ***********)
        IF Carga = Carga_Apagada THEN
            edge_sup := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SupervisorStateEvtExcls" to synchronize for event "Separador.c_der_on".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 4th edge in the location
         ***********)
        IF ESP_altura_clase = ALTA AND ESP_transferencia_cargada THEN
            edge_SupervisorStateEvtExcls := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Separador.c_der_on" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_ESP_altura_clase_1 := ESP_altura_clase;
        current_ESP_transferencia_cargada_1 := ESP_transferencia_cargada;
        current_Separador_1 := Separador;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "ESP_altura". *)
        IF edge_ESP_altura = 0 THEN
            (* Perform assignments of the 3rd edge of automaton "ESP_altura". *)
            (* Perform update of discrete variable "ESP_altura.clase". *)
            ESP_altura_clase := NINGUNA;
        END_IF;
        (* Perform assignments of automaton "ESP_transferencia". *)
        IF edge_ESP_transferencia = 0 THEN
            (* Perform assignments of the 4th edge of automaton "ESP_transferencia". *)
            (* Perform update of discrete variable "ESP_transferencia.cargada". *)
            ESP_transferencia_cargada := FALSE;
        END_IF;
        (* Perform assignments of automaton "Separador". *)
        IF edge_Separador = 0 THEN
            (* Perform assignments of the 2nd edge in location "Separador.Quieto". *)
            (* Perform update of current-location variable for automaton "Separador". *)
            Separador := Separador_Der;
        END_IF;
        (* Automaton "sup" has no assignments to perform. *)
        (* Automaton "SupervisorStateEvtExcls" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform controllable event "Separador.c_izq_off".
     *
     * - Automaton "ESP_transferencia" must always synchronize.
     * - Automaton "Separador" must always synchronize.
     * - Automaton "sup" must always synchronize.
     * - Automaton "SupervisorStateEvtExcls" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "ESP_transferencia" to synchronize for event "Separador.c_izq_off".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location:
     *   - 5th edge in the location
     ***********)
    IF TRUE THEN
        edge_ESP_transferencia := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "Separador" to synchronize for event "Separador.c_izq_off".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "Izq":
         *   - 1st edge in the location
         ***********)
        IF Separador = Separador_Izq THEN
            edge_Separador := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "sup" to synchronize for event "Separador.c_izq_off".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 5th edge in the location
         ***********)
        IF TRUE THEN
            edge_sup := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SupervisorStateEvtExcls" to synchronize for event "Separador.c_izq_off".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 5th edge in the location
         ***********)
        IF ESP_transferencia_llego THEN
            edge_SupervisorStateEvtExcls := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Separador.c_izq_off" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_ESP_transferencia_llego_3 := ESP_transferencia_llego;
        current_Separador_2 := Separador;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "ESP_transferencia". *)
        IF edge_ESP_transferencia = 0 THEN
            (* Perform assignments of the 5th edge of automaton "ESP_transferencia". *)
            (* Perform update of discrete variable "ESP_transferencia.llego". *)
            ESP_transferencia_llego := FALSE;
        END_IF;
        (* Perform assignments of automaton "Separador". *)
        IF edge_Separador = 0 THEN
            (* Perform assignments of the 1st edge in location "Separador.Izq". *)
            (* Perform update of current-location variable for automaton "Separador". *)
            Separador := Separador_Quieto;
        END_IF;
        (* Automaton "sup" has no assignments to perform. *)
        (* Automaton "SupervisorStateEvtExcls" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform controllable event "Separador.c_izq_on".
     *
     * - Automaton "ESP_altura" must always synchronize.
     * - Automaton "ESP_transferencia" must always synchronize.
     * - Automaton "Separador" must always synchronize.
     * - Automaton "sup" must always synchronize.
     * - Automaton "SupervisorStateEvtExcls" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "ESP_altura" to synchronize for event "Separador.c_izq_on".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location:
     *   - 3rd edge in the location
     ***********)
    IF TRUE THEN
        edge_ESP_altura := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "ESP_transferencia" to synchronize for event "Separador.c_izq_on".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 4th edge in the location
         ***********)
        IF TRUE THEN
            edge_ESP_transferencia := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "Separador" to synchronize for event "Separador.c_izq_on".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "Quieto":
         *   - 1st edge in the location
         ***********)
        IF Separador = Separador_Quieto THEN
            edge_Separador := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "sup" to synchronize for event "Separador.c_izq_on".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 6th edge in the location
         ***********)
        IF Carga = Carga_Apagada THEN
            edge_sup := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SupervisorStateEvtExcls" to synchronize for event "Separador.c_izq_on".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 3rd edge in the location
         ***********)
        IF ESP_altura_clase = BAJA AND ESP_transferencia_cargada THEN
            edge_SupervisorStateEvtExcls := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Separador.c_izq_on" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_ESP_altura_clase_2 := ESP_altura_clase;
        current_ESP_transferencia_cargada_2 := ESP_transferencia_cargada;
        current_Separador_3 := Separador;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "ESP_altura". *)
        IF edge_ESP_altura = 0 THEN
            (* Perform assignments of the 3rd edge of automaton "ESP_altura". *)
            (* Perform update of discrete variable "ESP_altura.clase". *)
            ESP_altura_clase := NINGUNA;
        END_IF;
        (* Perform assignments of automaton "ESP_transferencia". *)
        IF edge_ESP_transferencia = 0 THEN
            (* Perform assignments of the 4th edge of automaton "ESP_transferencia". *)
            (* Perform update of discrete variable "ESP_transferencia.cargada". *)
            ESP_transferencia_cargada := FALSE;
        END_IF;
        (* Perform assignments of automaton "Separador". *)
        IF edge_Separador = 0 THEN
            (* Perform assignments of the 1st edge in location "Separador.Quieto". *)
            (* Perform update of current-location variable for automaton "Separador". *)
            Separador := Separador_Izq;
        END_IF;
        (* Automaton "sup" has no assignments to perform. *)
        (* Automaton "SupervisorStateEvtExcls" has no assignments to perform. *)
    END_IF;
END_WHILE;
(* Register the first 9999 aborted loops. *)
IF loopCount >= 3 AND isProgress THEN
    loopsExhausted := MIN(loopsExhausted + 1, 9999);
END_IF;

(* --- Write PLC outputs. -------------------------------------------------- *)
(* Write algebraic variable "CargaEncendida" to PLC output. *)
BandaEntrada := Carga = Carga_Encendida;
(* Write algebraic variable "CargaEncendida" to PLC output. *)
CargarSeparador := Carga = Carga_Encendida;
(* Write algebraic variable "TransfiriendoIzq" to PLC output. *)
TransferirIzq := Separador = Separador_Izq;
(* Write algebraic variable "TransfiriendoDer" to PLC output. *)
TransferirDer := Separador = Separador_Der;
(* Write algebraic variable "Arrancado" to PLC output. *)
BandaIzq := Arranque = Arranque_Listo;
(* Write algebraic variable "Arrancado" to PLC output. *)
BandaDer := Arranque = Arranque_Listo;
(* Write algebraic variable "CargaEncendida" to PLC output. *)
Emisor := Carga = Carga_Encendida;
(* Write algebraic variable "Arrancado" to PLC output. *)
RemoverIzq := Arranque = Arranque_Listo;
(* Write algebraic variable "Arrancado" to PLC output. *)
RemoverDer := Arranque = Arranque_Listo;

(*------------------------------------------------------
 * CIF model overview:
 *
 * ----
 * Specification (top-level group):
 *
 * - Input variable "SensorCajaAlta".
 * - Input variable "SensorPallet".
 * - Input variable "SensorSaleDer".
 * - Input variable "SensorSaleIzq".
 * - Input variable "SensorSeparador".
 *
 * ----
 * Automaton "Arranque":
 *
 * - PLC current-location variable for automaton "Arranque".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_Arranque".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Arranque.u_listo".
 *
 * - No use of controllable events.
 *
 * ----
 * Automaton "Carga":
 *
 * - PLC current-location variable for automaton "Carga".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_Carga".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - No use of uncontrollable events.
 *
 * - Controllable event "Carga.c_off".
 * - Controllable event "Carga.c_on".
 *
 * ----
 * Automaton "ESP_altura":
 *
 * - Discrete variable "ESP_altura.alta".
 * - Discrete variable "ESP_altura.clase".
 *
 * - PLC edge selection variable "edge_ESP_altura".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Sensores.u_alta_llega".
 * - Uncontrollable event "Sensores.u_pallet_pasa".
 *
 * - Controllable event "Separador.c_der_on".
 * - Controllable event "Separador.c_izq_on".
 *
 * ----
 * Automaton "ESP_carga":
 *
 * - Discrete variable "ESP_carga.cargada".
 *
 * - PLC edge selection variable "edge_ESP_carga".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Sensores.u_caja_cargada".
 *
 * - Controllable event "Carga.c_off".
 *
 * ----
 * Automaton "ESP_nueva_caja":
 *
 * - Discrete variable "ESP_nueva_caja.salio".
 *
 * - PLC edge selection variable "edge_ESP_nueva_caja".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Sensores.u_sale_der".
 * - Uncontrollable event "Sensores.u_sale_izq".
 *
 * - Controllable event "Carga.c_on".
 *
 * ----
 * Automaton "ESP_transferencia":
 *
 * - Discrete variable "ESP_transferencia.cargada".
 * - Discrete variable "ESP_transferencia.llego".
 *
 * - PLC edge selection variable "edge_ESP_transferencia".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Sensores.u_caja_cargada".
 * - Uncontrollable event "Sensores.u_sale_der".
 * - Uncontrollable event "Sensores.u_sale_izq".
 *
 * - Controllable event "Separador.c_der_off".
 * - Controllable event "Separador.c_der_on".
 * - Controllable event "Separador.c_izq_off".
 * - Controllable event "Separador.c_izq_on".
 *
 * ----
 * Automaton "SAlta":
 *
 * - PLC current-location variable for automaton "SAlta".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_SAlta".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "SAlta.u_alto0".
 * - Uncontrollable event "SAlta.u_bajo0".
 * - Uncontrollable event "Sensores.u_alta_llega".
 * - Uncontrollable event "Sensores.u_alta_pasa".
 *
 * - No use of controllable events.
 *
 * ----
 * Automaton "SPallet":
 *
 * - PLC current-location variable for automaton "SPallet".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_SPallet".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "SPallet.u_alto0".
 * - Uncontrollable event "SPallet.u_bajo0".
 * - Uncontrollable event "Sensores.u_pallet_llega".
 * - Uncontrollable event "Sensores.u_pallet_pasa".
 *
 * - No use of controllable events.
 *
 * ----
 * Automaton "SSaleDer":
 *
 * - PLC current-location variable for automaton "SSaleDer".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_SSaleDer".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "SSaleDer.u_alto0".
 * - Uncontrollable event "SSaleDer.u_bajo0".
 * - Uncontrollable event "Sensores.u_sale_der".
 * - Uncontrollable event "u_libre_der".
 *
 * - No use of controllable events.
 *
 * ----
 * Automaton "SSaleIzq":
 *
 * - PLC current-location variable for automaton "SSaleIzq".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_SSaleIzq".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "SSaleIzq.u_alto0".
 * - Uncontrollable event "SSaleIzq.u_bajo0".
 * - Uncontrollable event "Sensores.u_sale_izq".
 * - Uncontrollable event "u_libre_izq".
 *
 * - No use of controllable events.
 *
 * ----
 * Automaton "SSeparador":
 *
 * - PLC current-location variable for automaton "SSeparador".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_SSeparador".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "SSeparador.u_alto0".
 * - Uncontrollable event "SSeparador.u_bajo0".
 * - Uncontrollable event "Sensores.u_caja_cargada".
 * - Uncontrollable event "Sensores.u_caja_descargada".
 *
 * - No use of controllable events.
 *
 * ----
 * Automaton "Sensores":
 *
 * - PLC edge selection variable "edge_Sensores".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Sensores.u_alta_llega".
 * - Uncontrollable event "Sensores.u_alta_pasa".
 * - Uncontrollable event "Sensores.u_caja_cargada".
 * - Uncontrollable event "Sensores.u_caja_descargada".
 * - Uncontrollable event "Sensores.u_pallet_llega".
 * - Uncontrollable event "Sensores.u_pallet_pasa".
 * - Uncontrollable event "Sensores.u_sale_der".
 * - Uncontrollable event "Sensores.u_sale_izq".
 *
 * - No use of controllable events.
 *
 * ----
 * Automaton "Separador":
 *
 * - PLC current-location variable for automaton "Separador".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_Separador".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - No use of uncontrollable events.
 *
 * - Controllable event "Separador.c_der_off".
 * - Controllable event "Separador.c_der_on".
 * - Controllable event "Separador.c_izq_off".
 * - Controllable event "Separador.c_izq_on".
 *
 * ----
 * Automaton "SupervisorStateEvtExcls":
 *
 * - PLC edge selection variable "edge_SupervisorStateEvtExcls".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - No use of uncontrollable events.
 *
 * - Controllable event "Carga.c_off".
 * - Controllable event "Carga.c_on".
 * - Controllable event "Separador.c_der_off".
 * - Controllable event "Separador.c_der_on".
 * - Controllable event "Separador.c_izq_off".
 * - Controllable event "Separador.c_izq_on".
 *
 * ----
 * Automaton "Temporizador":
 *
 * - Continuous variable "Temporizador.t".
 *
 * - PLC edge selection variable "edge_Temporizador".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Arranque.u_listo".
 *
 * - No use of controllable events.
 *
 * ----
 * Automaton "sup":
 *
 * - PLC edge selection variable "edge_sup".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - No use of uncontrollable events.
 *
 * - Controllable event "Carga.c_off".
 * - Controllable event "Carga.c_on".
 * - Controllable event "Separador.c_der_off".
 * - Controllable event "Separador.c_der_on".
 * - Controllable event "Separador.c_izq_off".
 * - Controllable event "Separador.c_izq_on".
 *------------------------------------------------------ *)
END_PROGRAM

CONFIGURATION Config0
    RESOURCE Res0 ON PLC
        TASK task0(INTERVAL := T#20ms, PRIORITY := 0);
        PROGRAM instance0 WITH task0 : MAIN;
    END_RESOURCE
END_CONFIGURATION
