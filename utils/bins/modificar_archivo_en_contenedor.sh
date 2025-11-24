#!/bin/bash
# modificar_archivo_en_contendor.sh

modificar_archivo_en_contendor(){
  #ARGs $SERVICE $PROPIEDAD $VALOR $RUTA_ARCHIVO $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX $DESCOMENTAR_PREVIAMENTE[0|1]
  # $DESCOMENTAR_PREVIAMENTE permite descomentar una línea y  eliminar los espacio previos a la propiedad
  
  SERVICE=$1
  PROPIEDAD=$2
  VALOR=$3
  RUTA_ARCHIVO=$4
  THROW_EXIT_ON_FAILURE=$5
  STDOUT_PREFIX=$6
  DESCOMENTAR_PREVIAMENTE=$7

  if [[ -z $SERVICE ]]; then
    echo "ERROR ::: No paso el valor de un contenedor de MySQL!"
    exit 1
  fi

  if [[ -z $PROPIEDAD ]]; then
    echo "ERROR ::: Debe proveer el nombre de la propiedad a modificar!"
    exit 1
  fi

  if [[ -z $RUTA_ARCHIVO ]]; then
    echo "ERROR ::: No puede subir un archivo al contenedor $SERVICE si no provee una ruta!"
    exit 1
  fi

  if [[ -z $THROW_EXIT_ON_FAILURE ]]; then
    THROW_EXIT_ON_FAILURE=1
  fi

  if [[ -z $DESCOMENTAR_PREVIAMENTE ]] || [[ $DESCOMENTAR_PREVIAMENTE -ne 1 ]]; then
     DESCOMENTAR_PREVIAMENTE=0
  fi

  consultar_existencia_archivo=$(docker exec $SERVICE test -f "$RUTA_ARCHIVO" && echo "0" || echo "1")
  if [[ $consultar_existencia_archivo -eq 1 ]]; then
    echo "ERROR ::: La RUTA $RUTA_ARCHIVO no contiene el archivo necesario!"
    exit 1
  fi

  if [[ $DESCOMENTAR_PREVIAMENTE -eq 1 ]]; then
    PROP_SIN_COMENTAR="${PROPIEDAD//#/}"
    docker exec -ti $SERVICE bash -c "sed -E -i \"s/^[[:space:]]*#*+[[:space:]]*($PROPIEDAD=[^ ]*)/$PROP_SIN_COMENTAR=$VALOR/\" \"$RUTA_ARCHIVO\""
  else
    docker exec -ti $SERVICE bash -c "sed -i \"s/^$PROPIEDAD=[^ ]*/$PROPIEDAD=$VALOR/\" $RUTA_ARCHIVO"
  fi
  $DIR_BINS/verificar_salida.sh "$?" "$THROW_EXIT_ON_FAILURE" "$STDOUT_PREFIX" # $STDOUT $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX[OPTIONAL]
}

DIR_BINS=$(dirname "$(realpath "$0")")
modificar_archivo_en_contendor "$1" "$2" "$3" "$4" "$5" "$6" "$7"
exit 0
