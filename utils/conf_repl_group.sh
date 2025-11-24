#!/bin/bash
# conf_repl_group.sh


generar_seeds(){
  ## Si el grupo va a contener mas de 3 nodos debe actualizarse el grupo de semillas

  # Se obtiene las seeds actuales
  seed=$SEEDS_DEFAULT

  # Dado el diseño si se debe actualizar es porque hay mas de dos nodo esclavos (y un nodo maestro)
  for ((i=3;i<=MAX_SLAVE;i++));
  do
    HOST=mysql_slave_$i:33061
    seed="$seed",$HOST
  done

  echo "$seed"
}

verificar_caso(){
  #ARG $CASO
  if [[ $1 -eq 0 ]]; then
    echo "0"
  else
    echo "1"
  fi
}

configurar_repl_grupo(){

  CANT_NODOS=$(($MAX_SLAVE + 1))
  FILE_CONF_CONTAINER=$DIR_CONF_CONTAINER/my.cnf

  SE_CARGO_MY_ALL_DB=1
  SE_CARGO_USER_ALL_DB=1

  # Si hay mas nodos que el default deben agregarse a la seed
  if [[ $MAX_SLAVE -ne 2 ]]; then
    VALUE_SEEDS=$(generar_seeds)
  fi

  for ((i=1; i<=CANT_NODOS;i++)); 
  do
    if [[ i -eq 1 ]]; then
      servicio="${SERVICES_NAME_MASTER}1"
      host="$HOST_MASTER"1
    else
      slave_num=$(($i - 1))
      servicio="${SERVICES_NAME_SLAVE}${slave_num}"
      host="$HOST_SLAVE"$slave_num
    fi

    # Se copian los archivos my.cnf
    echo "  => Copiando Archivos de configuración necesarios al nodo $i..."
    echo "   => Cargando my.cnf..."
    $DIR_BINS/subir_archivo.sh "$servicio" "$FILE_MY_CONF" "$FILE_CONF_CONTAINER" "    =>" # $SERVICE $PATH_HOST $PATH_CONTAINER $STDOUT_PREFIX

    if [[ $(verificar_caso "$?") -eq 1 ]]; then 
      SE_CARGO_MY_ALL_DB=0
    fi

    # Se copian los scripts necesarios para la configuración en grupo
    echo "   => Cargando script SQL necesarios..."
    $DIR_BINS/subir_archivo.sh "$servicio" "$DIR_SCRIPT_SQL_GROUP/." "/scripts/sql/" "    =>" # $SERVICE $PATH_HOST $PATH_CONTAINER $STDOUT_PREFIX

    ## Se configura las opciones en cada nodo
    echo "  => Iniciando configuración del nodo $i..."

    # LOCAL_ADDRESS
    echo "   => Actualizando \" $LOCAL_ADDRESS \" ... "
    $DIR_BINS/modificar_archivo_en_contenedor.sh "$servicio" "$LOCAL_ADDRESS" "$host:33061" "$FILE_CONF_CONTAINER" "1" "    =>" "0" # $SERVICE $PROPIEDAD $VALOR $RUTA_ARCHIVO $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX $DESCOMENTAR_PREVIAMENTE[OPTIONAL:0|1] (OLD) $SERVICE $PROPIEDAD $VALOR $RUTA_ARCHIVO $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX
    
    # SEEDS
    if [[ ! -z $VALUE_SEEDS ]]; then
      echo "   => Actualizando \" $GROUP_SEEDS \" ... "
      $DIR_BINS/modificar_archivo_en_contenedor.sh "$servicio" "$GROUP_SEEDS" "$VALUE_SEEDS" "$FILE_CONF_CONTAINER" "1" "    =>" "0" 
    fi

    if [[ $TYPE_REP_GRP == "multi" ]]; then
      echo "   => Activando Modo Multi-Primary..."
      echo "    => Desactivando modo Single-Primary ..."
      $DIR_BINS/modificar_archivo_en_contenedor.sh "$servicio" "group_replication_single_primary_mode" "OFF" "$FILE_CONF_CONTAINER" "1" "    =>" "0"

      echo "    => Activando la verificación de las actualizaciones entre los nodos... "
      $DIR_BINS/modificar_archivo_en_contenedor.sh "$servicio" "group_replication_enforce_update_everywhere_checks" "ON" "$FILE_CONF_CONTAINER" "1" "    =>" "0"
    fi

    # Se reinicia contenedor
    echo "  => Reiniciando servicio.." 
    docker compose restart $servicio && echo "   => OK"
  done

  for ((i=1; i<=CANT_NODOS;i++)); 
  do
    if [[ i -eq 1 ]]; then
      servicio="$SERVICES_NAME_MASTER"1
    else
      slave_num=$(($i - 1))
      servicio="$SERVICES_NAME_SLAVE"$slave_num
    fi

    if [[ $CONF_REP_USER -eq 0 ]]; then
      sleep 10
      echo "  => Terminando de configurar nodo $i"
      ## Se crea usuarios necesarios
      echo "   => Creando usuarios necesarios..."

      # Usuario necesario para la replicación
      echo "    => Creando usuario necesario para la replicación..."
      $DIR_BINS/realizar_query_contenedor.sh "$servicio" "SOURCE /scripts/sql/crear_usuario_replicacion_grupo.sql;" "     =>" # $SERVICIO $ACCION $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX[OPTIONAL]
      if [[ $(verificar_caso "$?") -eq 1 ]]; then 
        SE_CARGO_USER_ALL_DB=0
      fi

      # Usuario necesario para MySQL Router
      echo "    => Creando usuario necesario para MySQL Router..."
      $DIR_BINS/realizar_query_contenedor.sh "$servicio" "SOURCE /scripts/sql/usuario_mysql_router.sql;" "     =>"

      # Se configura los parámetros de replicación
      echo "    => Configurando parámetros de replicación..."
      $DIR_BINS/realizar_query_contenedor.sh "$servicio" "SOURCE /scripts/sql/aplicar_parametros_replicacion.sql;" "     =>"
    fi

  done
 
  if [[ $SE_CARGO_USER_ALL_DB -eq 1 ]]; then
    sed -i "s/^CONF_REP_USER=[^ ]*/CONF_REP_USER=1/" "$FILE_CONF"
  else
    echo "ERROR ::: No se pudo cargar el usuario encargado de la replicación en alguno de los nodos!"
  fi

  if [[ $SE_CARGO_MY_ALL_DB -eq 1 ]]; then
    sed -i "s/^CONF_MY_DB=[^ ]*/CONF_MY_DB=1/" "$FILE_CONF"
  else
    echo "ERROR ::: No se pudo cargar el archivo de configuración my.cnf en alguno de los nodos!"
  fi
  echo "[FIN CONFIGURACION]"
}
########################################################################################################################
##################################################### Scope GLOBAL ####################################################
########################################################################################################################

# Directorio del Proyecto
DIR_UTILS=$(dirname "$(realpath "$0")")
DIR_BINS=$DIR_UTILS/bins
DIR_PROYECTO=$DIR_UTILS/..

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

DIR_MY_CONF=$DIR_PROYECTO/data/mysql/conf/cluster
FILE_MY_CONF=$DIR_MY_CONF/my.cnf

# Dirección del archivo my.cnf en el contenedor
DIR_CONF_CONTAINER=/etc

DIR_UTILS=$(grep '^DIR_UTILS=' $FILE_CONF | cut -d'=' -f2)

DIR_SCRIPT_SQL=$DIR_PROYECTO/$(grep '^DIR_SCRIPT_SQL=' $FILE_CONF | cut -d'=' -f2)
DIR_SCRIPT_SQL_GROUP=$DIR_SCRIPT_SQL/group
DIR_SCRIPT_SQL_CONTAINER=$(grep '^DIR_SCRIPT_CONTAINER=' $FILE_CONF | cut -d'=' -f2)

# Nombre de los servicios 
SERVICES_NAME_MASTER=$(grep '^SERVICES_NAME_MASTER=' $FILE_CONF | cut -d'=' -f2)
SERVICES_NAME_SLAVE=$(grep '^SERVICES_NAME_SLAVE=' $FILE_CONF | cut -d'=' -f2)

# Nombre HOST de los servicios
HOST_MASTER=$(grep '^HOST_MASTER=' $FILE_CONF | cut -d'=' -f2)
HOST_SLAVE=$(grep '^HOST_SLAVE=' $FILE_CONF | cut -d'=' -f2)

# Cantidad de nodos maestros y esclavos
MAX_MASTER=$(grep '^MAX_MASTER=' $FILE_CONF | cut -d'=' -f2)
MAX_SLAVE=$(grep '^MAX_SLAVE=' $FILE_CONF | cut -d'=' -f2)

# Propiedades a modificar
LOCAL_ADDRESS=group_replication_local_address
GROUP_SEEDS=group_replication_group_seeds

# Propiedades por default
SEEDS_DEFAULT="mysql_master_1:33061,mysql_slave_1:33061,mysql_slave_2:33061"

# Tipo de replicación
TYPE_REP_GRP=$(grep '^TYPE_REP_GRP=' $FILE_CONF | cut -d'=' -f2)

if [[ $TYPE_REP_GRP != "single" ]] && [[ $TYPE_REP_GRP != "multi" ]]; then
  echo "INFO ::: La propiedad TYPE_REP_GRP debe ser 'single' ó 'multi' (sin comillas). En este caso es: $TYPE_REP_GRP , utilizando modo 'single'..."
  TYPE_REP_GRP=single
fi

CONF_REP_USER=$(grep '^CONF_REP_USER=' $FILE_CONF | cut -d'=' -f2)

configurar_repl_grupo
exit 0
