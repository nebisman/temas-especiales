TYPE Alimentador_location:
    (Alimentador_Apagado, Alimentador_Encendido);
END_TYPE
TYPE Boton_location:
    (Boton_Espera, Boton_Pulsado);
END_TYPE
TYPE SInicio_location:
    (SInicio_Desconocido, SInicio_Libre, SInicio_Cortado);
END_TYPE
PROGRAM MAIN
VAR
    in_SensorInicio AT %IX100.0 : BOOL;
    in_SensorFin AT %IX100.1 : BOOL;
    in_StartButton AT %IX100.2 : BOOL;
    BandaSalida AT %QX100.0 : BOOL;
    Emisor AT %QX100.1 : BOOL;
    Remover AT %QX100.2 : BOOL;
    BandaEmisor AT %QX100.3 : BOOL;
END_VAR
VAR
    SInicio: SInicio_location;
    SFin: SInicio_location;
    ESP_tres_cajas_pasaron: DINT;
    ESP_nueva_tanda_salieron: DINT;
    Alimentador: Alimentador_location;
    Caja_n: DINT;
    Boton: Boton_location;
    SensorInicio: BOOL;
    SensorFin: BOOL;
    StartButton: BOOL;
    firstRun: BOOL := TRUE;
    loopsExhausted: INT;
END_VAR
VAR_TEMP
    loopCount: DINT;
    b: BOOL;
    current_Alimentador: Alimentador_location;
    current_Alimentador_1: Alimentador_location;
    current_Boton: Boton_location;
    current_Caja_n: DINT;
    current_Caja_n_1: DINT;
    current_ESP_nueva_tanda_salieron: DINT;
    current_ESP_nueva_tanda_salieron_1: DINT;
    current_ESP_tres_cajas_pasaron: DINT;
    current_ESP_tres_cajas_pasaron_1: DINT;
    current_SFin: SInicio_location;
    current_SFin_1: SInicio_location;
    current_SFin_2: SInicio_location;
    current_SFin_3: SInicio_location;
    current_SInicio: SInicio_location;
    current_SInicio_1: SInicio_location;
    current_SInicio_2: SInicio_location;
    current_SInicio_3: SInicio_location;
    edge_Alimentador: BOOL;
    edge_Boton: BOOL;
    edge_Caja: BOOL;
    edge_ESP_nueva_tanda: BOOL;
    edge_ESP_tres_cajas: BOOL;
    edge_PlantStateEvtExcls: BOOL;
    edge_SFin: BOOL;
    edge_SInicio: BOOL;
    edge_SupervisorStateEvtExcls: BOOL;
    edge_sup: BOOL;
    eventEnabled: BOOL;
    ifResult: DINT;
    isProgress: BOOL;
END_VAR

(* This file is generated with CIF's PLC code generator from the Eclipse ESCET toolkit.
 *
 * Generator name:    CIF PLC code generator
 * Generator version: 13.0.0.v20260930-072049
 * Generation time:   2026-11-30 18:21:55 COT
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
(* Read PLC input and write it to input variable "StartButton". *)
StartButton := in_StartButton;

(* --- Initialize state. --------------------------------------------------- *)
IF firstRun THEN
    firstRun := FALSE;
    loopsExhausted := 0;

    (* Initialize the state variables. *)
    (* Initialize current-location variable for automaton "SInicio". *)
    SInicio := SInicio_Desconocido;
    (* Initialize current-location variable for automaton "SFin". *)
    SFin := SInicio_Desconocido;
    (* Initialize discrete variable "ESP_tres_cajas.pasaron". *)
    ESP_tres_cajas_pasaron := 0;
    (* Initialize discrete variable "ESP_nueva_tanda.salieron". *)
    ESP_nueva_tanda_salieron := 5;
    (* Initialize current-location variable for automaton "Alimentador". *)
    Alimentador := Alimentador_Apagado;
    (* Initialize discrete variable "Caja.n". *)
    Caja_n := 0;
    (* Initialize current-location variable for automaton "Boton". *)
    Boton := Boton_Espera;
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
     * Try to perform uncontrollable event "Boton.u_start".
     *
     * - Automaton "Boton" must always synchronize.
     * - Automaton "PlantStateEvtExcls" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "Boton" to synchronize for event "Boton.u_start".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Espera":
     *   - 1st edge in the location
     ***********)
    IF Boton = Boton_Espera THEN
        edge_Boton := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "PlantStateEvtExcls" to synchronize for event "Boton.u_start".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 1st edge in the location
         ***********)
        IF StartButton THEN
            edge_PlantStateEvtExcls := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Boton.u_start" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_Boton := Boton;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "Boton". *)
        IF edge_Boton = 0 THEN
            (* Perform assignments of the 1st edge in location "Boton.Espera". *)
            (* Perform update of current-location variable for automaton "Boton". *)
            Boton := Boton_Pulsado;
        END_IF;
        (* Automaton "PlantStateEvtExcls" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "Caja.u_inicio".
     *
     * - Automaton "Caja" must always synchronize.
     * - Automaton "ESP_tres_cajas" must always synchronize.
     * - Automaton "PlantStateEvtExcls" must always synchronize.
     * - Automaton "SInicio" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "Caja" to synchronize for event "Caja.u_inicio".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location:
     *   - 1st edge in the location
     ***********)
    IF Caja_n < 8 THEN
        edge_Caja := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "ESP_tres_cajas" to synchronize for event "Caja.u_inicio".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 1st edge in the location
         ***********)
        IF TRUE THEN
            edge_ESP_tres_cajas := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "PlantStateEvtExcls" to synchronize for event "Caja.u_inicio".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 4th edge in the location
         ***********)
        IF Boton = Boton_Pulsado THEN
            edge_PlantStateEvtExcls := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SInicio" to synchronize for event "Caja.u_inicio".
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
    (* All checks have been done. If variable "eventEnabled" still holds, event "Caja.u_inicio" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_Caja_n := Caja_n;
        current_ESP_tres_cajas_pasaron := ESP_tres_cajas_pasaron;
        current_SInicio := SInicio;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "Caja". *)
        IF edge_Caja = 0 THEN
            (* Perform assignments of the 1st edge of automaton "Caja". *)
            (* Perform update of discrete variable "Caja.n". *)
            Caja_n := current_Caja_n + 1;
        END_IF;
        (* Perform assignments of automaton "ESP_tres_cajas". *)
        IF edge_ESP_tres_cajas = 0 THEN
            (* Perform assignments of the 1st edge of automaton "ESP_tres_cajas". *)
            (* Perform update of discrete variable "ESP_tres_cajas.pasaron". *)
            IF current_ESP_tres_cajas_pasaron < 5 THEN
                ifResult := current_ESP_tres_cajas_pasaron + 1;
            ELSE
                ifResult := 5;
            END_IF;
            ESP_tres_cajas_pasaron := ifResult;
        END_IF;
        (* Perform assignments of automaton "SInicio". *)
        IF edge_SInicio = 0 THEN
            (* Perform assignments of the 1st edge in location "SInicio.Cortado". *)
            (* Perform update of current-location variable for automaton "SInicio". *)
            SInicio := SInicio_Libre;
        END_IF;
        (* Automaton "PlantStateEvtExcls" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "Caja.u_sale".
     *
     * - Automaton "Caja" must always synchronize.
     * - Automaton "ESP_nueva_tanda" must always synchronize.
     * - Automaton "PlantStateEvtExcls" must always synchronize.
     * - Automaton "SFin" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "Caja" to synchronize for event "Caja.u_sale".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location:
     *   - 2nd edge in the location
     ***********)
    IF Caja_n > 0 THEN
        edge_Caja := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "ESP_nueva_tanda" to synchronize for event "Caja.u_sale".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 1st edge in the location
         ***********)
        IF TRUE THEN
            edge_ESP_nueva_tanda := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "PlantStateEvtExcls" to synchronize for event "Caja.u_sale".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 5th edge in the location
         ***********)
        IF Boton = Boton_Pulsado THEN
            edge_PlantStateEvtExcls := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "SFin" to synchronize for event "Caja.u_sale".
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
    (* All checks have been done. If variable "eventEnabled" still holds, event "Caja.u_sale" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_Caja_n_1 := Caja_n;
        current_ESP_nueva_tanda_salieron := ESP_nueva_tanda_salieron;
        current_SFin := SFin;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "Caja". *)
        IF edge_Caja = 0 THEN
            (* Perform assignments of the 2nd edge of automaton "Caja". *)
            (* Perform update of discrete variable "Caja.n". *)
            Caja_n := current_Caja_n_1 - 1;
        END_IF;
        (* Perform assignments of automaton "ESP_nueva_tanda". *)
        IF edge_ESP_nueva_tanda = 0 THEN
            (* Perform assignments of the 1st edge of automaton "ESP_nueva_tanda". *)
            (* Perform update of discrete variable "ESP_nueva_tanda.salieron". *)
            IF current_ESP_nueva_tanda_salieron < 5 THEN
                ifResult := current_ESP_nueva_tanda_salieron + 1;
            ELSE
                ifResult := 5;
            END_IF;
            ESP_nueva_tanda_salieron := ifResult;
        END_IF;
        (* Perform assignments of automaton "SFin". *)
        IF edge_SFin = 0 THEN
            (* Perform assignments of the 1st edge in location "SFin.Cortado". *)
            (* Perform update of current-location variable for automaton "SFin". *)
            SFin := SInicio_Libre;
        END_IF;
        (* Automaton "PlantStateEvtExcls" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform uncontrollable event "SFin.u_cortado".
     *
     * - Automaton "SFin" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SFin" to synchronize for event "SFin.u_cortado".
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
    (* All checks have been done. If variable "eventEnabled" still holds, event "SFin.u_cortado" can occur. *)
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
     * Try to perform uncontrollable event "SFin.u_cortado0".
     *
     * - Automaton "SFin" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SFin" to synchronize for event "SFin.u_cortado0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 2nd edge in the location
     ***********)
    b := Boton = Boton_Pulsado;
    IF b THEN
        b := (NOT SensorFin);
    END_IF;
    IF SFin = SInicio_Desconocido AND b THEN
        edge_SFin := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SFin.u_cortado0" can occur. *)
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
     * Try to perform uncontrollable event "SFin.u_libre0".
     *
     * - Automaton "SFin" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SFin" to synchronize for event "SFin.u_libre0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 1st edge in the location
     ***********)
    b := Boton = Boton_Pulsado;
    IF b THEN
        b := SensorFin;
    END_IF;
    IF SFin = SInicio_Desconocido AND b THEN
        edge_SFin := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SFin.u_libre0" can occur. *)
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
     * Try to perform uncontrollable event "SInicio.u_cortado".
     *
     * - Automaton "SInicio" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SInicio" to synchronize for event "SInicio.u_cortado".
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
    (* All checks have been done. If variable "eventEnabled" still holds, event "SInicio.u_cortado" can occur. *)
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
     * Try to perform uncontrollable event "SInicio.u_cortado0".
     *
     * - Automaton "SInicio" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SInicio" to synchronize for event "SInicio.u_cortado0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 2nd edge in the location
     ***********)
    b := Boton = Boton_Pulsado;
    IF b THEN
        b := (NOT SensorInicio);
    END_IF;
    IF SInicio = SInicio_Desconocido AND b THEN
        edge_SInicio := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SInicio.u_cortado0" can occur. *)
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
     * Try to perform uncontrollable event "SInicio.u_libre0".
     *
     * - Automaton "SInicio" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "SInicio" to synchronize for event "SInicio.u_libre0".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Desconocido":
     *   - 1st edge in the location
     ***********)
    b := Boton = Boton_Pulsado;
    IF b THEN
        b := SensorInicio;
    END_IF;
    IF SInicio = SInicio_Desconocido AND b THEN
        edge_SInicio := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "SInicio.u_libre0" can occur. *)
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
     * Try to perform controllable event "Alimentador.c_off".
     *
     * - Automaton "Alimentador" must always synchronize.
     * - Automaton "ESP_tres_cajas" must always synchronize.
     * - Automaton "PlantStateEvtExcls" must always synchronize.
     * - Automaton "sup" must always synchronize.
     * - Automaton "SupervisorStateEvtExcls" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "Alimentador" to synchronize for event "Alimentador.c_off".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Encendido":
     *   - 1st edge in the location
     ***********)
    IF Alimentador = Alimentador_Encendido THEN
        edge_Alimentador := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "ESP_tres_cajas" to synchronize for event "Alimentador.c_off".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 2nd edge in the location
         ***********)
        IF TRUE THEN
            edge_ESP_tres_cajas := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "PlantStateEvtExcls" to synchronize for event "Alimentador.c_off".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 3rd edge in the location
         ***********)
        IF Boton = Boton_Pulsado THEN
            edge_PlantStateEvtExcls := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "sup" to synchronize for event "Alimentador.c_off".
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
         * Test edge of automaton "SupervisorStateEvtExcls" to synchronize for event "Alimentador.c_off".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 2nd edge in the location
         ***********)
        IF ESP_tres_cajas_pasaron = 5 THEN
            edge_SupervisorStateEvtExcls := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Alimentador.c_off" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_Alimentador := Alimentador;
        current_ESP_tres_cajas_pasaron_1 := ESP_tres_cajas_pasaron;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "Alimentador". *)
        IF edge_Alimentador = 0 THEN
            (* Perform assignments of the 1st edge in location "Alimentador.Encendido". *)
            (* Perform update of current-location variable for automaton "Alimentador". *)
            Alimentador := Alimentador_Apagado;
        END_IF;
        (* Perform assignments of automaton "ESP_tres_cajas". *)
        IF edge_ESP_tres_cajas = 0 THEN
            (* Perform assignments of the 2nd edge of automaton "ESP_tres_cajas". *)
            (* Perform update of discrete variable "ESP_tres_cajas.pasaron". *)
            ESP_tres_cajas_pasaron := 0;
        END_IF;
        (* Automaton "PlantStateEvtExcls" has no assignments to perform. *)
        (* Automaton "sup" has no assignments to perform. *)
        (* Automaton "SupervisorStateEvtExcls" has no assignments to perform. *)
    END_IF;

    (*************************************************************
     * Try to perform controllable event "Alimentador.c_on".
     *
     * - Automaton "Alimentador" must always synchronize.
     * - Automaton "ESP_nueva_tanda" must always synchronize.
     * - Automaton "PlantStateEvtExcls" must always synchronize.
     * - Automaton "sup" must always synchronize.
     * - Automaton "SupervisorStateEvtExcls" must always synchronize.
     *************************************************************)
    eventEnabled := TRUE;
    (*******************************
     * Check each synchronizing automaton for having an edge with a true guard.
     *******************************)
    (***********
     * Test edge of automaton "Alimentador" to synchronize for event "Alimentador.c_on".
     * This automaton must have an edge with a true guard to allow the event.
     *
     * Edge being tested:
     * - Location "Apagado":
     *   - 1st edge in the location
     ***********)
    IF Alimentador = Alimentador_Apagado THEN
        edge_Alimentador := 0;
    ELSE
        (* The automaton has no edge with a true guard. Skip to the next event. *)
        eventEnabled := FALSE;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "ESP_nueva_tanda" to synchronize for event "Alimentador.c_on".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 2nd edge in the location
         ***********)
        IF TRUE THEN
            edge_ESP_nueva_tanda := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "PlantStateEvtExcls" to synchronize for event "Alimentador.c_on".
         * This automaton must have an edge with a true guard to allow the event.
         *
         * Edge being tested:
         * - Location:
         *   - 2nd edge in the location
         ***********)
        IF Boton = Boton_Pulsado THEN
            edge_PlantStateEvtExcls := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    IF eventEnabled THEN
        (***********
         * Test edge of automaton "sup" to synchronize for event "Alimentador.c_on".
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
         * Test edge of automaton "SupervisorStateEvtExcls" to synchronize for event "Alimentador.c_on".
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
        IF b AND ESP_nueva_tanda_salieron = 5 THEN
            edge_SupervisorStateEvtExcls := 0;
        ELSE
            (* The automaton has no edge with a true guard. Skip to the next event. *)
            eventEnabled := FALSE;
        END_IF;
    END_IF;
    (* All checks have been done. If variable "eventEnabled" still holds, event "Alimentador.c_on" can occur. *)
    IF eventEnabled THEN
        isProgress := TRUE;
        (* Make temporary copies of assigned variables to preserve the old values while assigning new values. *)
        current_Alimentador_1 := Alimentador;
        current_ESP_nueva_tanda_salieron_1 := ESP_nueva_tanda_salieron;
        (*******************************
         * Perform the assignments of each synchronizing automaton.
         *******************************)
        (* Perform assignments of automaton "Alimentador". *)
        IF edge_Alimentador = 0 THEN
            (* Perform assignments of the 1st edge in location "Alimentador.Apagado". *)
            (* Perform update of current-location variable for automaton "Alimentador". *)
            Alimentador := Alimentador_Encendido;
        END_IF;
        (* Perform assignments of automaton "ESP_nueva_tanda". *)
        IF edge_ESP_nueva_tanda = 0 THEN
            (* Perform assignments of the 2nd edge of automaton "ESP_nueva_tanda". *)
            (* Perform update of discrete variable "ESP_nueva_tanda.salieron". *)
            ESP_nueva_tanda_salieron := 0;
        END_IF;
        (* Automaton "PlantStateEvtExcls" has no assignments to perform. *)
        (* Automaton "sup" has no assignments to perform. *)
        (* Automaton "SupervisorStateEvtExcls" has no assignments to perform. *)
    END_IF;
END_WHILE;
(* Register the first 9999 aborted loops. *)
IF loopCount >= 2 AND isProgress THEN
    loopsExhausted := MIN(loopsExhausted + 1, 9999);
END_IF;

(* --- Write PLC outputs. -------------------------------------------------- *)
(* Write algebraic variable "Arrancado" to PLC output. *)
BandaSalida := Boton = Boton_Pulsado;
(* Write algebraic variable "EmisorEncendido" to PLC output. *)
Emisor := Alimentador = Alimentador_Encendido;
(* Write algebraic variable "Arrancado" to PLC output. *)
Remover := Boton = Boton_Pulsado;
(* Write algebraic variable "EmisorEncendido" to PLC output. *)
BandaEmisor := Alimentador = Alimentador_Encendido;

(*------------------------------------------------------
 * CIF model overview:
 *
 * ----
 * Specification (top-level group):
 *
 * - Input variable "SensorFin".
 * - Input variable "SensorInicio".
 * - Input variable "StartButton".
 *
 * ----
 * Automaton "Alimentador":
 *
 * - PLC current-location variable for automaton "Alimentador".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_Alimentador".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - No use of uncontrollable events.
 *
 * - Controllable event "Alimentador.c_off".
 * - Controllable event "Alimentador.c_on".
 *
 * ----
 * Automaton "Boton":
 *
 * - PLC current-location variable for automaton "Boton".
 *   The current location of the automaton. It amongst others contains the edges that are considered for taking an event.
 *
 * - PLC edge selection variable "edge_Boton".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Boton.u_start".
 *
 * - No use of controllable events.
 *
 * ----
 * Automaton "Caja":
 *
 * - Discrete variable "Caja.n".
 *
 * - PLC edge selection variable "edge_Caja".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Caja.u_inicio".
 * - Uncontrollable event "Caja.u_sale".
 *
 * - No use of controllable events.
 *
 * ----
 * Automaton "ESP_nueva_tanda":
 *
 * - Discrete variable "ESP_nueva_tanda.salieron".
 *
 * - PLC edge selection variable "edge_ESP_nueva_tanda".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Caja.u_sale".
 *
 * - Controllable event "Alimentador.c_on".
 *
 * ----
 * Automaton "ESP_tres_cajas":
 *
 * - Discrete variable "ESP_tres_cajas.pasaron".
 *
 * - PLC edge selection variable "edge_ESP_tres_cajas".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Caja.u_inicio".
 *
 * - Controllable event "Alimentador.c_off".
 *
 * ----
 * Automaton "PlantStateEvtExcls":
 *
 * - PLC edge selection variable "edge_PlantStateEvtExcls".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - Uncontrollable event "Boton.u_start".
 * - Uncontrollable event "Caja.u_inicio".
 * - Uncontrollable event "Caja.u_sale".
 *
 * - Controllable event "Alimentador.c_off".
 * - Controllable event "Alimentador.c_on".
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
 * - Uncontrollable event "Caja.u_sale".
 * - Uncontrollable event "SFin.u_cortado".
 * - Uncontrollable event "SFin.u_cortado0".
 * - Uncontrollable event "SFin.u_libre0".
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
 * - Uncontrollable event "Caja.u_inicio".
 * - Uncontrollable event "SInicio.u_cortado".
 * - Uncontrollable event "SInicio.u_cortado0".
 * - Uncontrollable event "SInicio.u_libre0".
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
 * - Controllable event "Alimentador.c_off".
 * - Controllable event "Alimentador.c_on".
 *
 * ----
 * Automaton "sup":
 *
 * - PLC edge selection variable "edge_sup".
 *   Unique edge number of the edge within the automaton that was selected to perform the considered event.
 *
 * - No use of uncontrollable events.
 *
 * - Controllable event "Alimentador.c_off".
 * - Controllable event "Alimentador.c_on".
 *------------------------------------------------------ *)
END_PROGRAM

CONFIGURATION Config0
    RESOURCE Res0 ON PLC
        TASK task0(INTERVAL := T#20ms, PRIORITY := 0);
        PROGRAM instance0 WITH task0 : MAIN;
    END_RESOURCE
END_CONFIGURATION
