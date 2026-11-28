# Escenas de Open Industry Project

Escenas de [Open Industry Project](https://github.com/Open-Industry-Project/Open-Industry-Project)
(OIP), un simulador libre (licencia MIT) parecido a Factory I/O, para los notebooks de la banda
simple. Cada `.oip` es la carpeta del proyecto comprimida: la escena, el programa ST que genera el
notebook y una prueba del proyecto.

| Escena | Notebook | Programa |
|---|---|---|
| `banda_simple.oip` | `Banda_simple_emisor.ipynb`, `Banda_simple_emisor3.ipynb` | `Banda_simple_emisor.st`, `Banda_simple_emisor_3_cajas.st` |
| `banda_tres_cajas.oip` | `Banda_larga3_cajas.ipynb` | `Banda_larga_tres_cajas_start.st` |
| `banda_compuesta.oip` | `Banda_compuesta.ipynb` | `Banda_compuesta.st` |

Cada escena tiene las mismas señales que su escena de Factory I/O. Los sensores son
retrorreflectivos y valen 1 cuando no hay caja. El removedor de OIP no se cablea: retira las cajas
siempre, que es lo que hace `Remover := TRUE`.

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

### `banda_compuesta.oip`

Reproduce `banda_compuesta.factoryio`: el emisor deja las cajas en una banda de 4 m, `BandaEmisor`,
que las pasa a una banda de 6 m, `BandaSalida`, al final de la cual caen al removedor. `SensorInicio`
está al final de `BandaEmisor`, antes del paso a `BandaSalida`, y `SensorFin` al final de
`BandaSalida`. El pulsador START funciona igual que en `banda_tres_cajas.oip`, pero su señal se llama
`StartButton`, como en la escena de Factory I/O.

| Parte | Señal | Dirección |
|---|---|---|
| sensor al final de `BandaEmisor` | `SensorInicio` | `%IX100.0` |
| sensor al final de `BandaSalida` | `SensorFin` | `%IX100.1` |
| pulsador START | `StartButton` | `%IX100.2` |
| banda de salida, siempre encendida | `BandaSalida` | `%QX100.0` |
| emisor de cajas | `Emisor` | `%QX100.1` |
| banda del emisor | `BandaEmisor` | `%QX100.3` |

El emisor saca 40 cajas por minuto a ritmo fijo y se detiene junto con `BandaEmisor`: el programa
copia `BandaEmisor` en `Emisor`. Mientras está detenido conserva el tiempo que le faltaba para la
caja siguiente (*Keep spacing while held*), así que las cajas que esperan en `BandaEmisor` siguen
separadas cuando la banda arranca otra vez. Con las bandas a 1 m/s, las tres cajas de una tanda pasan
`SensorInicio` en 3 s, y la primera tarda 5,9 s en llegar a `SensorFin`. Así un `Caja-sale` nunca cae en
el mismo scan que un `Caja-inicio`, que el programa no puede atender juntos.

La prueba del proyecto, `tests/tandas_banda_compuesta.test.json`, pulsa START a 1,5 s escribiendo en
`%IX100.2`, la dirección que publica el pulsador. Comprueba lo siguiente:

* nada arranca antes del pulsador;
* `Emisor` sigue siempre a `BandaEmisor`, y `BandaSalida` queda encendida;
* `BandaEmisor` se detiene después de la primera tanda y vuelve a arrancar;
* nunca hay más de tres cajas entre `SensorInicio` y el final de `BandaSalida`;
* llegan al menos 30 cajas al removedor en 120 s.

Pasa con `npm run test-project` del repositorio de OIP.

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
   * *Discrete Inputs*: inicio 800, tamaño 2 (banda simple) o 3 (tres cajas y banda compuesta, por
     el pulsador).
   * *Coils*: inicio 800, tamaño 3 (banda simple) o 4 (tres cajas, por `Banda0`, y banda compuesta,
     por `BandaEmisor`).

   El notebook de CIF (`CIF_projects/LCS_banda_simple_emisor_tres_cajas_cif.ipynb`) usa la escena
   `banda_tres_cajas.oip` con su propio programa: las variables se llaman `in_SensorInicio`,
   `out_Emisor`, etc., con las mismas direcciones.
3. Cargue y compile el `.st` del notebook, ponga la escena en Play y pulse *Start PLC*.


