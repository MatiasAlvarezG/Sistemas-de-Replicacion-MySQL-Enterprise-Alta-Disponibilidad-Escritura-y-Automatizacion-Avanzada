#!/bin/bash
# conf_repl_master_slave.sh

iniciar_configuracion_maestro_esclavo(){
  # Se configura el nodo maestro
  sleep 180
  echo "(A) [Iniciando configuración del nodo maestro]"

  MAESTRO="$SERVICES_NAME_MASTER"1

  # Se configura el usuario 'rep_user' para la replicación 
  if [[ $(grep '^CONF_REP_USER=' $FILE_CONF | cut -d'=' -f2) -eq 0 ]]; then
      echo "  => Configurando usuario para la replicación..."
      sleep 3
      $DIR_BINS/realizar_query_contenedor.sh "$MAESTRO" "SOURCE /scripts/sql/usuario_rep_maestro_esclavo.sql" "  =>" # $SERVICIO $ACCION $THROW_EXIT_ON_FAILURE[esta fallando, saltar] $STDOUT_PREFIX[OPTIONAL]
      sed -i 's/^CONF_REP_USER=[^ ]*/CONF_REP_USER=1/' $FILE_CONF
  fi

  # Se configura los nodos esclavos
  echo "(B) [Iniciando configuración de los nodos esclavos]"
  sleep 1

  # Se configura el archivo de configuración si no fue configurado anteriormente
  if [[ $(grep '^CONF_MY_DB=' $FILE_CONF | cut -d'=' -f2) -eq 0 ]]; then
    echo "  => Configurando my.cnf..."
    for ((i=1;i<=$MAX_SLAVE;i++));
    do
      servicio="${SERVICES_NAME_SLAVE}${i}"
      $DIR_BINS/subir_archivo.sh "$servicio" "$DIR_PROYECTO/data/mysql/conf/maestro-esclavo/slave/my.cnf" "/etc/my.cnf" "   =>" #ARGs $SERVICE $PATH_HOST $PATH_CONTAINER $STDOUT_PREFIX
    done
    sed -i 's/^CONF_MY_DB=[^ ]*/CONF_MY_DB=1/' $FILE_CONF
  fi

  # Se configuran con los datos necesarios del binlog para la topología maestro-esclavo
  echo "[GET MASTER LOG STATUS - MAESTRO-ESCLAVO]"
  $DIR_BINS/obtener_datos_binlog.sh 

  if [[ $? -eq 1 ]]; then
      echo "ERROR ::: Algo falló... Finalizando servicios"
      $DIR_BINS/finalizar_servicios.sh
      exit 1
  fi

  # Se deja constancia de la configuración
  sed -i 's/^REP_M_E=[^ ]*/REP_M_E=1/' $FILE_CONF
}
########################################################################################################################
##################################################### Scope GLOBAL ####################################################
########################################################################################################################


DIR_UTILS=$(dirname "$(realpath "$0")")
DIR_BINS=$DIR_UTILS/bins

# Directorio del Proyecto
DIR_PROYECTO=$DIR_UTILS/..

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

DIR_MY_CONF=$DIR_PROYECTO/data/mysql/conf/maestro-esclavo
FILE_MY_CONF=$DIR_MY_CONF/my.cnf

DIR_CONF_CONTAINER=/etc

DIR_SCRIPT_SQL=$DIR_PROYECTO/$(grep '^DIR_SCRIPT_SQL=' $FILE_CONF | cut -d'=' -f2)
DIR_SCRIPT_SQL_CONTAINER=$(grep '^DIR_SCRIPT_CONTAINER=' $FILE_CONF | cut -d'=' -f2)

# Nombre de los servicios en docker
SERVICES_NAME_MASTER=$(grep '^SERVICES_NAME_MASTER=' $FILE_CONF | cut -d'=' -f2)
SERVICES_NAME_SLAVE=$(grep '^SERVICES_NAME_SLAVE=' $FILE_CONF | cut -d'=' -f2)

# Nombre del HOST 
HOST_MASTER=$(grep '^HOST_MASTER=' $FILE_CONF | cut -d'=' -f2)
HOST_SLAVE=$(grep '^HOST_SLAVE=' $FILE_CONF | cut -d'=' -f2)

# Cantidad de nodos maestros
MAX_MASTER=$(grep '^MAX_MASTER=' $FILE_CONF | cut -d'=' -f2)
MAX_SLAVE=$(grep '^MAX_SLAVE=' $FILE_CONF | cut -d'=' -f2)

iniciar_configuracion_maestro_esclavo

exit 0
