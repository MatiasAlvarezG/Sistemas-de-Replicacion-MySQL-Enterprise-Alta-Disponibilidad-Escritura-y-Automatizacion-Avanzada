#!/bin/bash

# destruir_servicios.sh
# ARGs $FLAG[-v|--volume|""] 
# NOTA: "-v" ó "--volume" es para borrar los volúmenes. Si no pasa nada simplemente se borra los servicios pero se mantiene los volúmenes.

destruir_servicios(){
# ARG: $FLAG

  DELETE_VOL=$1

  if [[ $(grep '^BUILD=' $FILE_CONF | cut -d'=' -f2) -eq 0 ]]; then
    $DIR_BINS/escribir_comentario.sh "INFO ::: Los servicios ya fueron eliminados o nunca se construyeron! "
    $DIR_BINS/usage.sh
    exit 0
  fi

  $DIR_BINS/escribir_comentario.sh "INFO ::: Frenando y removiendo los servicios. Esto puede llevar un poco de tiempo."
  cd $DIR_PROYECTO

  if [[ -z $DELETE_VOL ]] || [[ $DELETE_VOL == "-v" ]] || [[ $DELETE_VOL == "--volume" ]]; then
    docker compose down $1
  else
    docker compose down
  fi

  if [[ $? -eq 0 ]]; then
    # Se deja los valores de configuración por defecto
    # Configuraciones
    for PROP in ${RESET_SERVICES[@]}
    do
      if [[ $PROP == "TYPE_REP_GRP" ]]; then
        sed -i 's/^'$PROP'=[^ ]*/'$PROP'=single/' $FILE_CONF
      elif [[ $PROP == "TYPE_SYNC" ]]; then
        sed -i 's/^'$PROP'=[^ ]*/'$PROP'=async/' $FILE_CONF
      elif [[ $PROP == "TOP_TYPE" ]]; then
        sed -i 's/^'$PROP'=[^ ]*/'$PROP'=/' $FILE_CONF
      else
        sed -i 's/^'$PROP'=[^ ]*/'$PROP'=0/' $FILE_CONF
      fi
    done

    $DIR_BINS/escribir_comentario.sh "INFO ::: Se eliminó con exito todos los contenedores!"
    $DIR_BINS/usage.sh
    exit 0
  else
    $DIR_BINS/escribir_comentario.sh "ERROR ::: No se pudo eliminar con exito los contenedores!"
    exit 1
  fi
}

DIR_BINS=$(dirname "$(realpath "$0")")
DIR_UTILS=$DIR_BINS/..

# Directorio del Proyecto
DIR_PROYECTO=$DIR_UTILS/..

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat


DELETE_VOL=$1

RESET_SERVICES=$2
if [[ -z $RESET_SERVICES ]]; then
  RESET_SERVICES=("BUILD" "TOP_TYPE" "REP_M_E" "REP_M_M" "REP_C" "REP_GR" "TYPE_REP_GRP" "CONF_REP" "CONF_REP_USER" "CONF_MY_DB" "DB_CREATE_TABLES" "DB_LOAD_DATA" "TYPE_SYNC" "CONF_SYNC")
fi

destruir_servicios "$DELETE_VOL" 
 
exit 0
