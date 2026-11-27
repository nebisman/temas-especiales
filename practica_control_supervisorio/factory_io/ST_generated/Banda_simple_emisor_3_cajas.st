FUNCTION_BLOCK random_number
	VAR_INPUT
		IN : BOOL;
	END_VAR
	VAR
		M : BOOL;
		INIT : BOOL;
	END_VAR
	VAR_OUTPUT
		OUT : DINT;
	END_VAR

	IF INIT = 0 THEN
		{#include <stdio.h>}
		{#include <stdlib.h>}
		IN := 1;
	END_IF;
	IF M = 0 and IN = 1 THEN
		{SetFbVar(OUT,rand())}
	END_IF;
END_FUNCTION_BLOCK
PROGRAM tesis0
	VAR
		random : random_number;
		random_num : DINT;
		state : ARRAY [0..1] OF DINT;
		RE_INICIO : R_TRIG;
		RE_SALE : R_TRIG;
	END_VAR
	VAR
		Banda AT %QX100.0 : BOOL;
 		Remover AT %QX100.2 : BOOL;
 		Emisor AT %QX100.1 : BOOL;
		SensorInicio AT %IX100.0 : BOOL;
		SensorFin AT %IX100.1 : BOOL;
	END_VAR
	RE_INICIO(CLK:= SensorInicio);
	RE_SALE(CLK:= SensorFin);
	random(
		IN := True,
		OUT => random_num);
	IF state[0] = 0 & RE_INICIO.Q THEN
  		state[0] := 1;
  	ELSIF state[0] = 1 & RE_SALE.Q THEN
  		state[0] := 3;
  	ELSIF state[0] = 2 & RE_INICIO.Q THEN
  		state[0] := 5;
  	ELSIF state[0] = 3 & RE_INICIO.Q THEN
  		state[0] := 6;
  	ELSIF state[0] = 4 & RE_SALE.Q THEN
  		state[0] := 8;
  	ELSIF state[0] = 5 & RE_SALE.Q THEN
  		state[0] := 9;
  	ELSIF state[0] = 6 & RE_SALE.Q THEN
  		state[0] := 11;
  	ELSIF state[0] = 7 & RE_INICIO.Q THEN
  		state[0] := 13;
  	ELSIF state[0] = 8 & RE_INICIO.Q THEN
  		state[0] := 14;
  	ELSIF state[0] = 9 & RE_INICIO.Q THEN
  		state[0] := 14;
  	ELSIF state[0] = 10 & RE_SALE.Q THEN
  		state[0] := 3;
  	ELSIF state[0] = 11 & RE_INICIO.Q THEN
  		state[0] := 15;
  	ELSIF state[0] = 12 & RE_SALE.Q THEN
  		state[0] := 17;
  	ELSIF state[0] = 13 & RE_SALE.Q THEN
  		state[0] := 18;
  	ELSIF state[0] = 14 & RE_SALE.Q THEN
  		state[0] := 18;
  	ELSIF state[0] = 15 & RE_SALE.Q THEN
  		state[0] := 20;
  	ELSIF state[0] = 16 & RE_INICIO.Q THEN
  		state[0] := 22;
  	ELSIF state[0] = 17 & RE_INICIO.Q THEN
  		state[0] := 23;
  	ELSIF state[0] = 18 & RE_INICIO.Q THEN
  		state[0] := 23;
  	ELSIF state[0] = 19 & RE_SALE.Q THEN
  		state[0] := 11;
  	ELSIF state[0] = 20 & RE_INICIO.Q THEN
  		state[0] := 24;
  	ELSIF state[0] = 21 & RE_SALE.Q THEN
  		state[0] := 25;
  	ELSIF state[0] = 22 & RE_SALE.Q THEN
  		state[0] := 26;
  	ELSIF state[0] = 23 & RE_SALE.Q THEN
  		state[0] := 26;
  	ELSIF state[0] = 24 & RE_SALE.Q THEN
  		state[0] := 20;
  	ELSIF state[0] = 25 & RE_INICIO.Q THEN
  		state[0] := 28;
  	ELSIF state[0] = 26 & RE_INICIO.Q THEN
  		state[0] := 28;
  	ELSIF state[0] = 27 & RE_SALE.Q THEN
  		state[0] := 20;
  	ELSIF state[0] = 28 & RE_SALE.Q THEN
  		state[0] := 26;
  	END_IF;


	CASE state[0] OF
  		0:
  			Emisor := 1;
		1:
  			Emisor := 1;
		3:
  			Emisor := 1;
		5:
  			Emisor := 0;
  		6:
  			Emisor := 1;
		9:
  			Emisor := 0;
  		11:
  			Emisor := 1;
		13:
  			Emisor := 0;
  		14:
  			Emisor := 0;
  		15:
  			Emisor := 1;
		18:
  			Emisor := 0;
  		22:
  			Emisor := 0;
  		23:
  			Emisor := 0;
  		26:
  			Emisor := 0;
  		28:
  			Emisor := 0;
  	END_CASE;
	IF state[0] = 0 & Emisor THEN
  		state[0] := 2;
  	ELSIF state[0] = 1 & Emisor THEN
  		state[0] := 4;
  	ELSIF state[0] = 3 & Emisor THEN
  		state[0] := 7;
  	ELSIF state[0] = 5 & NOT Emisor THEN
  		state[0] := 10;
  	ELSIF state[0] = 6 & Emisor THEN
  		state[0] := 12;
  	ELSIF state[0] = 9 & NOT Emisor THEN
  		state[0] := 3;
  	ELSIF state[0] = 11 & Emisor THEN
  		state[0] := 16;
  	ELSIF state[0] = 13 & NOT Emisor THEN
  		state[0] := 19;
  	ELSIF state[0] = 14 & NOT Emisor THEN
  		state[0] := 6;
  	ELSIF state[0] = 15 & Emisor THEN
  		state[0] := 21;
  	ELSIF state[0] = 18 & NOT Emisor THEN
  		state[0] := 11;
  	ELSIF state[0] = 22 & NOT Emisor THEN
  		state[0] := 27;
  	ELSIF state[0] = 23 & NOT Emisor THEN
  		state[0] := 15;
  	ELSIF state[0] = 26 & NOT Emisor THEN
  		state[0] := 20;
  	ELSIF state[0] = 28 & NOT Emisor THEN
  		state[0] := 24;
  	END_IF;

	Banda := TRUE;
 	Remover := TRUE;
 
END_PROGRAM

CONFIGURATION Config0

	RESOURCE Res0 ON PLC
		TASK task0(INTERVAL := T#20ms,PRIORITY := 0);
		PROGRAM instance0 WITH task0 : tesis0;
	END_RESOURCE
END_CONFIGURATION