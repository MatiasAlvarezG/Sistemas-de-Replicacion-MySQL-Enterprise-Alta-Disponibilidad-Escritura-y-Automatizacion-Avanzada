#!/bin/bash

# obtener_datos_binlog.sh
# ARG $FILE_SCRIPT (RUTA que referencia al script a modificar los parámetros de replicación EN EL CONTENEDOR)
# Si no se provee se utiliza la ruta propuesta en conf.dat. Este script se utilizará únicamente con la topología maestro-esclavo.

# NOTA: Este Scripts esta pensado para el caso de uso sin GTID. Provee las propiedades: SOURCE_LOG_FILE y SOURCE_LOG_POS

configurar_parametros_replicacion_sin_gtid(){
  # Nombre del nodo maestro 1
  NAME_MASTER="$SERVICES_NAME_MASTER"1

  # Se obtiene el file y la posicion del LOG
  DATA=$(docker exec -ti $NAME_MASTER /usr/bin/mysql -u root -pMysql_p4ssw0rd2025 -e "SHOW BINARY LOG STATUS;" | grep -v "Using a password" | grep -v "+-" | awk 'NR==2 {print $2, $4}')
  
  SOURCE_LOG_FILE=$(echo "$DATA" | awk '{print $1}')
  $DIR_BINS/verificar_valor_no_nulo.sh "SOURCE_LOG_FILE" "$SOURCE_LOG_FILE"
       
  SOURCE_LOG_POS=$(echo "$DATA" | awk '{print $2}')
  $DIR_BINS/verificar_valor_no_nulo.sh "SOURCE_LOG_POS" "$SOURCE_LOG_POS"

  # Se configura cada esclavo
  for ((i=1;i<=$MAX_SLAVE;i++)); do
    servicio="${SERVICES_NAME_SLAVE}${i}"
    echo "  => Actualizando configuración esclavo $i ($servicio)..."     
    $DIR_BINS/modificar_archivo_en_contenedor.sh "$servicio" "  SOURCE_LOG_FILE" "'$SOURCE_LOG_FILE'," "$FILE_SCRIPT" "0" "   =>" "0"  # $SERVICE $PROPIEDAD $VALOR $RUTA_ARCHIVO $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX $DESCOMENTAR_PREVIAMENTE[OPTIONAL:0|1]          
    $DIR_BINS/modificar_archivo_en_contenedor.sh "$servicio" "  SOURCE_LOG_POS" "$SOURCE_LOG_POS," "$FILE_SCRIPT" "0" "   =>" "0"

    
    # Se aplica los parámetros de replicación
    echo "  => Aplicando configuración..."
    # [TEST]
    sleep 5
    $DIR_BINS/realizar_query_contenedor.sh "$servicio" "SOURCE $FILE_SCRIPT;" "   =>" # ARGs $SERVICIO $ACCION $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX[OPTIONAL]
    sleep 1
  done
}


######################################################################################################################
################################################### SCOPE GLOBAL ####################################################
######################################################################################################################

DIR_BINS=$(dirname "$(realpath "$0")")
DIR_UTILS=$DIR_BINS/..

# Directorio del Proyecto
DIR_PROYECTO=$DIR_UTILS/..

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

# Directorio y script en el contenedor MYSQL
DIR_SCRIPT_CONTAINER=$(grep '^DIR_SCRIPT_CONTAINER=' $FILE_CONF | cut -d'=' -f2)
SCRIPT_NAME=$(grep '^SCRIPT_NAME_CONF_SLAVE_4_M_S=' $FILE_CONF | cut -d'=' -f2)

# FILE_SCRIPT HACE REFERENCIA AL SCRIPT QUE CONTIENE LOS PARÁMETROS DE REPLICACIÓN a modificar
FILE_SCRIPT=$1

if [[ -z $FILE_SCRIPT ]]; then
  FILE_SCRIPT=$DIR_SCRIPT_CONTAINER/$(grep '^SCRIPT_NAME_CONF_SLAVE_4_M_S=' $FILE_CONF | cut -d'=' -f2)
fi


# Nombre de los servicios en docker
SERVICES_NAME_SLAVE=$(grep '^SERVICES_NAME_SLAVE=' $FILE_CONF | cut -d'=' -f2)
SERVICES_NAME_MASTER=$(grep '^SERVICES_NAME_MASTER=' $FILE_CONF | cut -d'=' -f2)

# Nombre de HOST MASTER 
HOST_NAME_MASTER=$(grep '^HOST_NAME_MASTER=' $FILE_CONF | cut -d'=' -f2)

# Cantidad de esclavos y maestros
MAX_SLAVE=$(grep '^MAX_SLAVE=' $FILE_CONF | cut -d'=' -f2)
MAX_MASTER=$(grep '^MAX_MASTER=' $FILE_CONF | cut -d'=' -f2)

# Puertos 
INIT_PORT=$(grep '^INIT_PORT=' $FILE_CONF | cut -d'=' -f2)
FINAL_PORT=$(grep '^FINAL_PORT=' $FILE_CONF | cut -d'=' -f2)

configurar_parametros_replicacion_sin_gtid
exit 0