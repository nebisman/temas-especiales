# Escenas de Open Industry Project

Escenas de [Open Industry Project](https://github.com/Open-Industry-Project/Open-Industry-Project)
(OIP), un simulador libre (licencia MIT) parecido a Factory I/O, para los notebooks de la banda
simple. Cada `.oip` es la carpeta del proyecto comprimida: la escena, el programa ST que genera el
notebook y una prueba del proyecto.

| Escena | Notebook | Programa |
|---|---|---|
| `banda_simple.oip` | `LCS_banda_simple_emisor_openplc.ipynb` | `Banda_simple_emisor.st` |
| `banda_tres_cajas.oip` | `Banda_larga3_cajas.ipynb` | `Banda_larga_tres_cajas_start.st` |
| `banda_tres_cajas_cif.oip` | `LCS_banda_simple_emisor_tres_cajas_cif.ipynb` (CIF y Eclipse ESCET) | `Banda_simple_emisor_tres_cajas_cif.st` |

La escena tiene las mismas señales que la de Factory I/O. Los sensores son retrorreflectivos y valen
1 cuando no hay caja. El removedor de OIP no se cablea: retira las cajas siempre, que es lo que hace
`Remover := TRUE`.

| Parte | Señal | Dirección |
|---|---|---|
| sensor al comienzo de la banda | `SensorInicio` | `%IX100.0` |
| sensor al final de la banda | `SensorFin` | `%IX100.1` |
| banda | `Banda` | `%QX100.0` |
| emisor de cajas | `Emisor` | `%QX100.1` |
| segunda banda (solo tres cajas) | `Banda0` | `%QX100.3` |
| pulsador START (solo tres cajas) | `BotonStart` | `%IX100.2` |

En `banda_tres_cajas.oip` nada arranca hasta que se pulsa START, el botón verde del poste que está
junto al comienzo de la banda. Con la escena en marcha, selecciónelo (clic sobre él o sobre
*Push Button* en el árbol de la escena) y pulse la tecla **C** (*Use selected part*). Un clic solo lo
selecciona. Es un pulsador momentáneo, como el de Factory I/O: cada pulsación deja `BotonStart` en 1
durante 0,3 s.

## Con el PLC interno, en el navegador

Abra <https://www.openindustryproject.org/app/>, importe el `.oip` desde el menú del proyecto y pulse
Play. El programa del notebook corre en el PLC de OIP.

## Con OpenPLC Runtime

1. Instale la aplicación de escritorio de OIP (Windows o Linux); el navegador no abre conexiones de
   red. Abra la escena y, en *Simulation > PLC Controllers…*, elija *An external PLC* y luego
   *The PLC polls the simulator*, puerto 5020.
2. En OpenPLC, en *Slave Devices*, agregue un *Generic Modbus TCP Device* con la IP del computador
   donde corre OIP, el puerto 5020 y Slave ID 1. En OIP la dirección `%IXb.n` es la entrada
   discreta 8b+n y `%QXb.n` la bobina 8b+n, así que los inicios son 800:
   * *Discrete Inputs*: inicio 800, tamaño 2 (banda simple) o 3 (tres cajas, por `BotonStart`).
   * *Coils*: inicio 800, tamaño 3 (banda simple) o 4 (tres cajas, por `Banda0`).

   Las dos escenas de tres cajas son la misma; cambia el programa. En el de CIF las variables se
   llaman `in_SensorInicio`, `out_Emisor`, etc., con las mismas direcciones.
3. Cargue y compile el `.st` del notebook, ponga la escena en Play y pulse *Start PLC*.


