#!/bin/bash

# verificar_replicacion_exitosa.sh
# NOTA: 
# (1) Debe haber ejecutado el script adentro del entorno virtual. Por ende el entorno virtual ya fue creado, iniciado y instalado las librerias necesarias.
# (2) El script no válida que la versión de python sea válida [3.8;3.12]. La versión testeada es 3.10.12 y 3.12. 

DIR_TEST=$(dirname "$(realpath "$0")")
DIR_UTILS=$DIR_TEST/..
DIR_BINS=$DIR_UTILS/bins

# Directorio del Proyecto
DIR_PROYECTO=$DIR_UTILS/..
DIR_DATA=$DIR_PROYECTO/data

# Directorio de python
DIR_PY=$DIR_DATA/python
DIR_PY_TEST=$DIR_PY/test_topologias
DIR_PY_VENV=$DIR_PY/venv

# Archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

# VERSIONES VALIDAS DE PYTHON
VERSION_MIN=3.8.0
VERSION_MAX=3.12.0

BIN_PYTHON=$(command -v python)
BIN_PYTHON3=$(command -v python3)

if [[ -z $BIN_PYTHON ]]; then
  if [[ -z $BIN_PYTHON3 ]]; then
    echo "ERROR ::: No se detectó el binario de Python. ¿Instaló python (entre la versiones $VERSION_MIN y $VERSION_MAX)? Recuerde instalar el entorno virtual y las librerías necesarias. Luego inicie el entorno virtual y vuelva a ejecutar el script del proyecto."
    exit 1
  fi
  BIN_PYTHON=$BIN_PYTHON3
fi

$BIN_PYTHON $DIR_PY_TEST/ejecutar_test.py "$FILE_CONF"

exit 0