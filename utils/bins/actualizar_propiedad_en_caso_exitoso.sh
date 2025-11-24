#!/bin/bash
# actualizar_propiedad_en_caso_exitoso.sh
# ARGs $STDOUT $PROPIEDAD $VALOR_ACTUALIZAR $PATH[OPTIONAL] $MSG_ERROR[IGNORAR ERROR :::]
# En caso de no proporcionar PATH se utiliza la ruta de conf.dat

actualizar_propiedad_en_caso_exitoso(){
  STDOUT=$1
  PROPIEDAD=$2
  VALOR_ACTUALIZAR=$3
  PATH=$4
  MSG_ERROR=$5
  
  if [[ -z $PATH ]]; then
    PATH=$FILE_CONF
  fi

  if [[ ! -f $PATH ]]; then
    echo "ERROR ::: No existe el archivo en la ruta especificada ($PATH)"
    exit 1
  fi

  if [[ $STDOUT -eq 0 ]]; then
    $SED -i "s/^$PROPIEDAD=[^ ]*/$PROPIEDAD=$VALOR_ACTUALIZAR/" "$PATH"
  else
    if [[ ! -z $ERROR ]]; then
     echo "  => ERROR ::: $MSG_ERROR"
    fi
    exit 1
  fi
}

# Se obtiene el paradero del comando sed
SED=$(command -v sed)
if [ -z "$SED" ]; then
    echo "ERROR ::: El comando sed no está instalado."
    exit 1
fi

DIR_BINS=$(dirname "$(realpath "$0")")
DIR_UTILS=$DIR_BINS/..

# Directorio del Proyecto
DIR_PROYECTO=$DIR_UTILS/..

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

actualizar_propiedad_en_caso_exitoso "$1" "$2" "$3" "$4" "$5"
exit 0