TYPE Arranque_location:
    (Arranque_Esperando, Arranque_Listo);
END_TYPE
TYPE Caja_location:
    (Caja_C0, Caja_C1, Caja_C2, Caja_C3);
END_TYPE
TYPE ESP_nueva_tanda_location:
    (ESP_nueva_tanda_N0, ESP_nueva_tanda_N1, ESP_nueva_tanda_N2, ESP_nueva_tanda_N3);
END_TYPE
TYPE ESP_tres_cajas_location:
    (ESP_tres_cajas_E1, ESP_tres_cajas_E2, ESP_tres_cajas_E3, ESP_tres_cajas_E4);
END_TYPE
TYPE Emisor_location:
    (Emisor_Apagado, Emisor_Encendido);
END_TYPE
TYPE SInicio_location:
    (SInicio_Desconocido, SInicio_Libre, SInicio_Cortado);
END_TYPE
PROGRAM MAIN
VAR
    in_SensorInicio AT %IX100.0 : BOOL;
    in_SensorFin AT %IX100.1 : BOOL;
    out_Banda AT %QX100.0 : BOOL;
    out_Emisor AT %QX100.1 : BOOL;
    out_Remover AT %QX100.2 : BOOL;
    out_Banda0 AT %QX100.3 : BOOL;
END_VAR
VAR
    ton_Temporizador_t: TON;
    Arranque: Arranque_location;
    SInicio: SInicio_location;
    SFin: SInicio_location;
    Emisor: Emisor_location;
    Caja: Caja_location;
    ESP_tres_cajas: ESP_tres_cajas_location;
    ESP_nueva_tanda: ESP_nueva_tanda_location;
    SensorInicio: BOOL;
    SensorFin: BOOL;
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
    current_Caja: Caja_location;
    current_Caja_1: Caja_location;
    current_ESP_nueva_tanda: ESP_nueva_tanda_location;
    current_ESP_nueva_tanda_1: ESP_nueva_tanda_location;
    current_ESP_tres_cajas: ESP_tres_cajas_location;
    current_ESP_tres_cajas_1: ESP_tres_cajas_location;
    current_Emisor: Emisor_location;
    current_Emisor_1: Emisor_location;
    current_SFin: SInicio_location;
    current_SFin_1: SInicio_location;
    current_SFin_2: SInicio_location;
    current_SFin_3: SInicio_location;
    current_SInicio: SInicio_location;
    current_SInicio_1: SInicio_location;
    current_SInicio_2: SInicio_location;
    current_SInicio_3: SInicio_location;
    edge_Arranque: BOOL;
    edge_Caja: BYTE;
    edge_ESP_nueva_tanda: BYTE;
    edge_ESP_tres_cajas: BYTE;
    edge_Emisor: BOOL;
    edge_SFin: BOOL;
    edge_SInicio: BOOL;
    edge_SupervisorStateEvtExcls: BOOL;
    edge_Temporizador: BOOL;
    edge_sup: BOOL;
    eventEnabled: BOOL;
    isProgress: BOOL;
    timeOut: BOOL;
END_VAR

(* This file is generated with CIF's PLC code generator from the Eclipse ESCET toolkit.
 *
 * Generator name:    CIF PLC code generator
 * Generator version: 12.0.0.v20260629-220356
 * Generation time:   2026-11-25 19:36:53 COT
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
(* Read PLC input and write it to input variable "SensorInicio". *)
SensorInicio := in_SensorInicio;
(* Read PLC input and write it to input variable "SensorFin". *)
SensorFin := in_SensorFin;

(* --- Initialize state or update continuous variables. -------------------- *)
IF firstRun THEN
    firstRun := FALSE;
    loopsExhausted := 0;

    (* Initialize the state variables. *)
    (* Initialize current-location variable for automaton "Arranque". *)
    Arranque := Arranque_Esperando;
    (* Initialize current-location variable for automaton "SInicio". *)
    SInicio := SInicio_Desconocido;
    (* Initialize current-location variable for automaton "SFin". *)
    SFin := SInicio_Desconocido;
    (* Initialize current-location variable for automaton "Emisor". *)
    Emisor := Emisor_Apagado;
    (* Initialize current-location variable for automaton "Caja". *)
    Caja := Caja_C0;
    (* Initialize current-location variable for automaton "ESP_tres_cajas". *)
    ESP_tres_cajas := ESP_tres_cajas_E1;
    (* Initialize current-location variable for automaton "ESP_nueva_tanda". *)
    ESP_nueva_tanda := ESP_nueva_tanda_N0;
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
     * Try to perform uncontrollable event "Arranque_listo".
     *
     * - Automaton "Arranque" must always synchronize.
     * - Automaton "Temporizador" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "Arranque" to synchronize for event "Arranque_listo".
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
         * Test edge of automaton "Temporizador" to synchronize for event "Arranque_listo".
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
    (* All checks have been done. If variable "eventEnabled" still holds, event "Arranque_listo" can occur. *)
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
     * Try to perform uncontrollable event "Caja_inicio".
     *
     * - Automaton "Caja" must always synchronize.
     * - Automaton "ESP_tres_cajas" must always synchronize.
     * - Automaton "SInicio" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edges of automaton "Caja" to synchronize for event "Caja_inicio".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edges being tested:
     * - Location "C0":
     *   - 1st edge in the location
     * - Location "C1":
     *   - 1st edge in the location
     * - Location "C2":
     *   - 1st edge in the location
     ***********)
    IF Caja = Caja_C0 THEN
        edge_Caja := 0;
    ELSIF Caja = Caja_C1 THEN
        edge_Caja := 1;
    ELSIF Caja = Caja_C2 THEN
        edge_Caja := 2;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edges of automaton "ESP_tres_cajas" to synchronize for event "Caja_inicio".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edges being tested:
         * - Location "E1":
         *   - 1st edge in the location
         * - Location "E2":
         *   - 1st edge in the location
         * - Location "E3":
         *   - 1st edge in the location
         * - Location "E4":
         *   - 2nd edge in the location
         ***********)
        IF ESP_tres_cajas = ESP_tres_cajas_E1 THEN
            edge_ESP_tres_cajas := 0;
        ELSIF ESP_tres_cajas = ESP_tres_cajas_E2 THEN
            edge_ESP_tres_cajas := 1;
        ELSIF ESP_tres_cajas = ESP_tres_cajas_E3 THEN
            edge_ESP_tres_cajas := 2;
        ELSIF ESP_tres_cajas = ESP_tres_cajas_E4 THEN
            edge_ESP_tres_cajas := 3;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SInicio" to synchronize for event "Caja_inicio".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "Cortado":
         *   - 1st edge in the location
         ***********)
        IF SInicio = SInicio_Cortado AND SensorInicio THEN
            edge_SInicio := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Caja_inicio" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_Caja := Caja;
        current_ESP_tres_cajas := ESP_tres_cajas;
        current_SInicio := SInicio;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "Caja". *)
        IF edge_Caja = 0 THEN
            (* Perform assignments of the 1st edge in location "Caja.C0". *)
            (* Perform update of current-location variable for automaton "Caja". *)
            Caja := Caja_C1;
        ELSIF edge_Caja = 1 THEN
            (* Perform assignments of the 1st edge in location "Caja.C1". *)
            (* Perform update of current-location variable for automaton "Caja". *)
            Caja := Caja_C2;
        ELSIF edge_Caja = 2 THEN
            (* Perform assignments of the 1st edge in location "Caja.C2". *)
            (* Perform update of current-location variable for automaton "Caja". *)
            Caja := Caja_C3;
        END_IF;
        (* Perform assignments of automaton "ESP_tres_cajas". *)
        IF edge_ESP_tres_cajas = 0 THEN
            (* Perform assignments of the 1st edge in location "ESP_tres_cajas.E1". *)
            (* Perform update of current-location variable for automaton "ESP_tres_cajas". *)
            ESP_tres_cajas := ESP_tres_cajas_E2;
        ELSIF edge_ESP_tres_cajas = 1 THEN
            (* Perform assignments of the 1st edge in location "ESP_tres_cajas.E2". *)
            (* Perform update of current-location variable for automaton "ESP_tres_cajas". *)
            ESP_tres_cajas := ESP_tres_cajas_E3;
        ELSIF edge_ESP_tres_cajas = 2 THEN
            (* Perform assignments of the 1st edge in location "ESP_tres_cajas.E3". *)
            (* Perform update of current-location variable for automaton "ESP_tres_cajas". *)
            ESP_tres_cajas := ESP_tres_cajas_E4;
        END_IF;
        (* Perform assignments of automaton "SInicio". *)
        IF edge_SInicio = 0 THEN
            (* Perform assignments of the 1st edge in location "SInicio.Cortado". *)
            (* Perform update of current-location variable for automaton "SInicio". *)
            SInicio := SInicio_Libre;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "Caja_sale".
     *
     * - Automaton "Caja" must always synchronize.
     * - Automaton "ESP_nueva_tanda" must always synchronize.
     * - Automaton "SFin" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edges of automaton "Caja" to synchronize for event "Caja_sale".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edges being tested:
     * - Location "C1":
     *   - 2nd edge in the location
     * - Location "C2":
     *   - 2nd edge in the location
     * - Location "C3":
     *   - 1st edge in the location
     ***********)
    IF Caja = Caja_C1 THEN
        edge_Caja := 0;
    ELSIF Caja = Caja_C2 THEN
        edge_Caja := 1;
    ELSIF Caja = Caja_C3 THEN
        edge_Caja := 2;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edges of automaton "ESP_nueva_tanda" to synchronize for event "Caja_sale".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edges being tested:
         * - Location "N0":
         *   - 2nd edge in the location
         * - Location "N1":
         *   - 1st edge in the location
         * - Location "N2":
         *   - 1st edge in the location
         * - Location "N3":
         *   - 1st edge in the location
         ***********)
        IF ESP_nueva_tanda = ESP_nueva_tanda_N0 THEN
            edge_ESP_nueva_tanda := 0;
        ELSIF ESP_nueva_tanda = ESP_nueva_tanda_N1 THEN
            edge_ESP_nueva_tanda := 1;
        ELSIF ESP_nueva_tanda = ESP_nueva_tanda_N2 THEN
            edge_ESP_nueva_tanda := 2;
        ELSIF ESP_nueva_tanda = ESP_nueva_tanda_N3 THEN
            edge_ESP_nueva_tanda := 3;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SFin" to synchronize for event "Caja_sale".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "Cortado":
         *   - 1st edge in the location
         ***********)
        IF SFin = SInicio_Cortado AND SensorFin THEN
            edge_SFin := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Caja_sale" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_Caja_1 := Caja;
        current_ESP_nueva_tanda := ESP_nueva_tanda;
        current_SFin := SFin;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "Caja". *)
        IF edge_Caja = 0 THEN
            (* Perform assignments of the 2nd edge in location "Caja.C1". *)
            (* Perform update of current-location variable for automaton "Caja". *)
            Caja := Caja_C0;
        ELSIF edge_Caja = 1 THEN
            (* Perform assignments of the 2nd edge in location "Caja.C2". *)
            (* Perform update of current-location variable for automaton "Caja". *)
            Caja := Caja_C1;
        ELSIF edge_Caja = 2 THEN
            (* Perform assignments of the 1st edge in location "Caja.C3". *)
            (* Perform update of current-location variable for automaton "Caja". *)
            Caja := Caja_C2;
        END_IF;
        (* Perform assignments of automaton "ESP_nueva_tanda". *)
        IF edge_ESP_nueva_tanda = 1 THEN
            (* Perform assignments of the 1st edge in location "ESP_nueva_tanda.N1". *)
            (* Perform update of current-location variable for automaton "ESP_nueva_tanda". *)
            ESP_nueva_tanda := ESP_nueva_tanda_N2;
        ELSIF edge_ESP_nueva_tanda = 2 THEN
            (* Perform assignments of the 1st edge in location "ESP_nueva_tanda.N2". *)
            (* Perform update of current-location variable for automaton "ESP_nueva_tanda". *)
            ESP_nueva_tanda := ESP_nueva_tanda_N3;
        ELSIF edge_ESP_nueva_tanda = 3 THEN
            (* Perform assignments of the 1st edge in location "ESP_nueva_tanda.N3". *)
            (* Perform update of current-location variable for automaton "ESP_nueva_tanda". *)
            ESP_nueva_tanda := ESP_nueva_tanda_N0;
        END_IF;
        (* Perform assignments of automaton "SFin". *)
        IF edge_SFin = 0 THEN
            (* Perform assignments of the 1st edge in location "SFin.Cortado". *)
            (* Perform update of current-location variable for automaton "SFin". *)
            SFin := SInicio_Libre;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SFin_cortado".
     *
     * - Automaton "SFin" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SFin" to synchronize for event "SFin_cortado".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Libre":
     *   - 1st edge in the location
     ***********)
    IF SFin = SInicio_Libre AND (NOT SensorFin) THEN
        edge_SFin := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SFin_cortado" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SFin_1 := SFin;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SFin". *)
        IF edge_SFin = 0 THEN
            (* Perform assignments of the 1st edge in location "SFin.Libre". *)
            (* Perform update of current-location variable for automaton "SFin". *)
            SFin := SInicio_Cortado;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SFin_cortado0".
     *
     * - Automaton "SFin" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SFin" to synchronize for event "SFin_cortado0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 2nd edge in the location
     ***********)
    b := Arranque = Arranque_Listo;
    IF b THEN
        b := (NOT SensorFin);
    END_IF;
    IF SFin = SInicio_Desconocido AND b THEN
        edge_SFin := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SFin_cortado0" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SFin_2 := SFin;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SFin". *)
        IF edge_SFin = 0 THEN
            (* Perform assignments of the 2nd edge in location "SFin.Desconocido". *)
            (* Perform update of current-location variable for automaton "SFin". *)
            SFin := SInicio_Cortado;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SFin_libre0".
     *
     * - Automaton "SFin" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SFin" to synchronize for event "SFin_libre0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 1st edge in the location
     ***********)
    b := Arranque = Arranque_Listo;
    IF b THEN
        b := SensorFin;
    END_IF;
    IF SFin = SInicio_Desconocido AND b THEN
        edge_SFin := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SFin_libre0" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SFin_3 := SFin;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SFin". *)
        IF edge_SFin = 0 THEN
            (* Perform assignments of the 1st edge in location "SFin.Desconocido". *)
            (* Perform update of current-location variable for automaton "SFin". *)
            SFin := SInicio_Libre;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SInicio_cortado".
     *
     * - Automaton "SInicio" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SInicio" to synchronize for event "SInicio_cortado".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Libre":
     *   - 1st edge in the location
     ***********)
    IF SInicio = SInicio_Libre AND (NOT SensorInicio) THEN
        edge_SInicio := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SInicio_cortado" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SInicio_1 := SInicio;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SInicio". *)
        IF edge_SInicio = 0 THEN
            (* Perform assignments of the 1st edge in location "SInicio.Libre". *)
            (* Perform update of current-location variable for automaton "SInicio". *)
            SInicio := SInicio_Cortado;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SInicio_cortado0".
     *
     * - Automaton "SInicio" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SInicio" to synchronize for event "SInicio_cortado0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 2nd edge in the location
     ***********)
    b := Arranque = Arranque_Listo;
    IF b THEN
        b := (NOT SensorInicio);
    END_IF;
    IF SInicio = SInicio_Desconocido AND b THEN
        edge_SInicio := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SInicio_cortado0" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SInicio_2 := SInicio;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SInicio". *)
        IF edge_SInicio = 0 THEN
            (* Perform assignments of the 2nd edge in location "SInicio.Desconocido". *)
            (* Perform update of current-location variable for automaton "SInicio". *)
            SInicio := SInicio_Cortado;
        END_IF;
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SInicio_libre0".
     *
     * - Automaton "SInicio" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SInicio" to synchronize for event "SInicio_libre0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 1st edge in the location
     ***********)
    b := Arranque = Arranque_Listo;
    IF b THEN
        b := SensorInicio;
    END_IF;
    IF SInicio = SInicio_Desconocido AND b THEN
        edge_SInicio := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SInicio_libre0" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_SInicio_3 := SInicio;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "SInicio". *)
        IF edge_SInicio = 0 THEN
            (* Perform assignments of the 1st edge in location "SInicio.Desconocido". *)
            (* Perform update of current-location variable for automaton "SInicio". *)
            SInicio := SInicio_Libre;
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
WHILE isProgress AND loopCount < 2 DO
    loopCount := loopCount + 1;
    isProgress := FALSE;

    (*************************************************************
     * Try to perform controllable event "Emisor_OFF".
     *
     * - Automaton "Emisor" must always synchronize.
     * - Automaton "ESP_tres_cajas" must always synchronize.
     * - Automaton "sup" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "Emisor" to synchronize for event "Emisor_OFF".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Encendido":
     *   - 1st edge in the location
     ***********)
    IF Emisor = Emisor_Encendido THEN
        edge_Emisor := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "ESP_tres_cajas" to synchronize for event "Emisor_OFF".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "E4":
         *   - 1st edge in the location
         ***********)
        IF ESP_tres_cajas = ESP_tres_cajas_E4 THEN
            edge_ESP_tres_cajas := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "sup" to synchronize for event "Emisor_OFF".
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
    (* All checks have been done. If variable "eventEnabled" still holds, event "Emisor_OFF" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_ESP_tres_cajas_1 := ESP_tres_cajas;
        current_Emisor := Emisor;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "Emisor". *)
        IF edge_Emisor = 0 THEN
            (* Perform assignments of the 1st edge in location "Emisor.Encendido". *)
            (* Perform update of current-location variable for automaton "Emisor". *)
            Emisor := Emisor_Apagado;
        END_IF;
        (* Perform assignments of automaton "ESP_tres_cajas". *)
        IF edge_ESP_tres_cajas = 0 THEN
            (* Perform assignments of the 1st edge in location "ESP_tres_cajas.E4". *)
            (* Perform update of current-location variable for automaton "ESP_tres_cajas". *)
            ESP_tres_cajas := ESP_tres_cajas_E1;
        END_IF;
        (* Automaton "sup" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform controllable event "Emisor_ON".
     *
     * - Automaton "Emisor" must always synchronize.
     * - Automaton "ESP_nueva_tanda" must always synchronize.
     * - Automaton "sup" must always synchronize.
     * - Automaton "SupervisorStateEvtExcls" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "Emisor" to synchronize for event "Emisor_ON".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Apagado":
     *   - 1st edge in the location
     ***********)
    IF Emisor = Emisor_Apagado THEN
        edge_Emisor := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "ESP_nueva_tanda" to synchronize for event "Emisor_ON".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location "N0":
         *   - 1st edge in the location
         ***********)
        IF ESP_nueva_tanda = ESP_nueva_tanda_N0 THEN
            edge_ESP_nueva_tanda := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "sup" to synchronize for event "Emisor_ON".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 2nd edge in the location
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
         * Test edge of automaton "SupervisorStateEvtExcls" to synchronize for event "Emisor_ON".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 1st edge in the location
         ***********)
        b := SInicio <> SInicio_Desconocido;
        IF b THEN
            b := SFin <> SInicio_Desconocido;
        END_IF;
        IF b THEN
            edge_SupervisorStateEvtExcls := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Emisor_ON" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_ESP_nueva_tanda_1 := ESP_nueva_tanda;
        current_Emisor_1 := Emisor;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "Emisor". *)
        IF edge_Emisor = 0 THEN
            (* Perform assignments of the 1st edge in location "Emisor.Apagado". *)
            (* Perform update of current-location variable for automaton "Emisor". *)
            Emisor := Emisor_Encendido;
        END_IF;
        (* Perform assignments of automaton "ESP_nueva_tanda". *)
        IF edge_ESP_nueva_tanda = 0 THEN
            (* Perform assignments of the 1st edge in location "ESP_nueva_tanda.N0". *)
            (* Perform update of current-location variable for automaton "ESP_nueva_tanda". *)
            ESP_nueva_tanda := ESP_nueva_tanda_N1;
        END_IF;
        (* Automaton "sup" has no assignments to perform. *)
        (* Automaton "SupervisorStateEvtExcls" has no assignments to perform. *)
    END_IF;
END_WHILE;
(* Register the first 9999 aborted loops. *)
IF loopCount >= 2 AND isProgress THEN
    loopsExhausted := MIN(loopsExhausted + 1, 9999);
END_IF;

(* --- Write PLC outputs. -------------------------------------------------- *)
(* Write algebraic variable "Siempre" to PLC output. *)
out_Banda := TRUE;
(* Write algebraic variable "EmisorEncendido" to PLC output. *)
out_Emisor := Emisor = Emisor_Encendido;
(* Write algebraic variable "Siempre" to PLC output. *)
out_Remover := TRUE;
(* Write algebraic variable "Siempre" to PLC output. *)
out_Banda0 := TRUE;

(*------------------------------------------------------
 * CIF model overview:
 *
 * ----
 * Specification (top-level group):
 *
 * - Input variable "SensorFin".
 * - Input variable "SensorInicio".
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
 * - Uncontrollable event "Arranque_listo".
 *
 * - No use of controllable events.
 *
 * ----
 * Automaton "Caja":
 *
 * - PLC current-location variable for automaton "Caja".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_Caja".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Caja_inicio".
 * - Uncontrollable event "Caja_sale".
 *
 * - No use of controllable events.
 *
 * ----
 * Automaton "ESP_nueva_tanda":
 *
 * - PLC current-location variable for automaton "ESP_nueva_tanda".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_ESP_nueva_tanda".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Caja_sale".
 *
 * - Controllable event "Emisor_ON".
 *
 * ----
 * Automaton "ESP_tres_cajas":
 *
 * - PLC current-location variable for automaton "ESP_tres_cajas".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_ESP_tres_cajas".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Caja_inicio".
 *
 * - Controllable event "Emisor_OFF".
 *
 * ----
 * Automaton "Emisor":
 *
 * - PLC current-location variable for automaton "Emisor".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_Emisor".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - No use of uncontrollable events.
 *
 * - Controllable event "Emisor_OFF".
 * - Controllable event "Emisor_ON".
 *
 * ----
 * Automaton "SFin":
 *
 * - PLC current-location variable for automaton "SFin".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_SFin".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Caja_sale".
 * - Uncontrollable event "SFin_cortado".
 * - Uncontrollable event "SFin_cortado0".
 * - Uncontrollable event "SFin_libre0".
 *
 * - No use of controllable events.
 *
 * ----
 * Automaton "SInicio":
 *
 * - PLC current-location variable for automaton "SInicio".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_SInicio".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Caja_inicio".
 * - Uncontrollable event "SInicio_cortado".
 * - Uncontrollable event "SInicio_cortado0".
 * - Uncontrollable event "SInicio_libre0".
 *
 * - No use of controllable events.
 *
 * ----
 * Automaton "SupervisorStateEvtExcls":
 *
 * - PLC edge selection variable "edge_SupervisorStateEvtExcls".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - No use of uncontrollable events.
 *
 * - Controllable event "Emisor_ON".
 *
 * ----
 * Automaton "Temporizador":
 *
 * - Continuous variable "Temporizador.t".
 *
 * - PLC edge selection variable "edge_Temporizador".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Arranque_listo".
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
 * - Controllable event "Emisor_OFF".
 * - Controllable event "Emisor_ON".
 *------------------------------------------------------ *)
END_PROGRAM

CONFIGURATION Config0
    RESOURCE Res0 ON PLC
        TASK task0(INTERVAL := T#20ms, PRIORITY := 0);
        PROGRAM instance0 WITH task0 : MAIN;
    END_RESOURCE
END_CONFIGURATION
