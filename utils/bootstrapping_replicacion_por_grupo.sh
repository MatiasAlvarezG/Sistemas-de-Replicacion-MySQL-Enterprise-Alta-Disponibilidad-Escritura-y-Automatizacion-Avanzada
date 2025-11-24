#!/bin/bash
# bootstrapping_replicacion_por_grupo.sh
# ARG $STDOUT_PREFIX

# Nota:
 # (1)
  # Dado que se desconoce que tipo de replicación en grupo se esta procesando se tomará como nodo primario el nodo maestro 1.
  # En el caso que este en modo multi-primary seria indistinto preocuparse por cual nodo es el primario o secundario pero si es importante en el modo single-primary.
 # (2)
  # El script funciona solo si utiliza el script ejecutar_proyecto en modo replicación por grupo.
  # Ya que es necesario que se haya cargado y configurado los archivos necesarios. 

iniciar_replica(){
  # Se inicia el nodo primario
  $DIR_BINS/realizar_query_contenedor.sh "$MAESTRO" "SOURCE $DIR_SCRIPT_SQL_CONTAINER/iniciar_nodo_primario.sql;" "$STDOUT_PREFIX" # $SERVICIO $ACCION $STDOUT_PREFIX[OPTIONAL]

  # Se inicia el nodo secundario
  for ((i=1;i<=$MAX_SLAVE;i++)); 
  do
    servicio="${SERVICES_NAME_SLAVE}${i}"
    $DIR_BINS/realizar_query_contenedor.sh "$servicio" "SOURCE $DIR_SCRIPT_SQL_CONTAINER/iniciar_nodo_secundario.sql;" "$STDOUT_PREFIX" # $SERVICIO $ACCION $STDOUT_PREFIX[OPTIONAL]
  done

  # Se consulta el estado del cluster
  sleep 5
  echo "$STDOUT_PREFIX Consultando situación del Cluster"
  $DIR_BINS/realizar_query_contenedor.sh "$MAESTRO" "SELECT * FROM performance_schema.replication_group_members;" " $STDOUT_PREFIX"
}


STDOUT_PREFIX=$1

DIR_UTILS=$(dirname "$(realpath "$0")")
DIR_BINS=$DIR_UTILS/bins

# Directorio del Proyecto
DIR_PROYECTO=$DIR_UTILS/..

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

DIR_SCRIPT_SQL_CONTAINER=$(grep '^DIR_SCRIPT_CONTAINER=' $FILE_CONF | cut -d'=' -f2)

# Nombre de los servicios 
SERVICES_NAME_MASTER=$(grep '^SERVICES_NAME_MASTER=' $FILE_CONF | cut -d'=' -f2)
SERVICES_NAME_SLAVE=$(grep '^SERVICES_NAME_SLAVE=' $FILE_CONF | cut -d'=' -f2)

# NODO MAESTRO A UTILIZAR
MAESTRO="$SERVICES_NAME_MASTER"1

# Cantidad de nodos maestros y esclavos
MAX_MASTER=$(grep '^MAX_MASTER=' $FILE_CONF | cut -d'=' -f2)
MAX_SLAVE=$(grep '^MAX_SLAVE=' $FILE_CONF | cut -d'=' -f2)

iniciar_replica
exit 0
