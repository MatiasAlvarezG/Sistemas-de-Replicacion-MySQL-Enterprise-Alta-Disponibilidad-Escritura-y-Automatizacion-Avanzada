#!/bin/bash

# conf_repl_master_master.sh
# ARG $TYPE
# Se debe proporcionar TYPE ["CIRCULAR", "MAESTRO-MAESTRO"] ya que diferencia el tipo de topología (anillo/circular(+ 3 nodos) o maestro-maestro (2 nodos)). 

# Script para ser utilizado únicamente en replicación maestro-maestro ó circular. 
# Requiere: Que existan 2 ó mas servicios master y estén ON. 
# Se encarga de configurar los archivos my.cnf con los valores apropiados (sin importar cantidad de nodos) y se cargan los privilegios.
# Carga la configuración a cada nodo y los reinicia. 


########################################################################################################################
################################################ Funciones de utilidades ###############################################
########################################################################################################################

actualizar_y_configurar_GTID(){
  # ARGs $SERVICE $HOST $CHANNEL

  SERVICE=$1
  HOST=$2
  CHANNEL=$3

  PATH=/scripts/sql/conf_master_channel.sql

  # Se modifica las fuente GTID
  $DIR_BINS/modificar_archivo_en_contenedor.sh "$SERVICE" "  SOURCE_HOST" "'$HOST'," "$PATH" "1" "   =>" "0"  # $SERVICE $PROPIEDAD $VALOR $RUTA_ARCHIVO $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX $DESCOMENTAR_PREVIAMENTE[OPTIONAL:0|1] (OLD) $SERVICE $PROPIEDAD $VALOR $RUTA_ARCHIVO $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX

  # Se actualiza el nombre del canal (no se utiliza modificar_archivo_en_contenedor.sh ya que espera igualdades)
  docker exec -ti "$SERVICE" bash -c "sed -i \"s/^  FOR CHANNEL ;/  FOR CHANNEL '$CHANNEL';/\" \"$PATH\""
  $DIR_BINS/verificar_salida.sh "$?" "1" "   =>" # $STDOUT $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX[OPTIONAL]

  # Se agrega las fuentes GTID
  $DIR_BINS/realizar_query_contenedor.sh "$SERVICE" "SOURCE $PATH;" "0" "     =>" # $SERVICIO $ACCION $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX[OPTIONAL]
}

verificar_caso(){
  #ARG $CASO
  if [[ $1 -eq 0 ]]; then
    echo "0"
  else
    echo "1"
  fi
}

iniciar_configuracion_maestro-maestro(){

  SE_CARGO_MY_ALL_DB=1
  SE_CARGO_USER_ALL_DB=1
  se_configuro_usuario_rep=$(grep '^CONF_REP_USER=' $FILE_CONF | cut -d'=' -f2)

  # Se verifica la existencia de my.cnf
  echo "  => Verificando que exista el archivo my.cnf..." && sleep 1 
  $DIR_BINS/verificar_existencia_archivo.sh "$FILE_CONF" "   =>" # $FILE $STDOUT_PREFIX

  # Se modifica la propiedad auto_increment_increment basada en la cantidad de maestros a utilizar
  sed -i "s/^auto_increment_increment=[^ ]*/auto_increment_increment=$MAX_MASTER/" "$FILE_MY_CONF"
  
  # Se sube my.cnf a cada nodo y se crea y carga el usuario encargado de la replicación
  for ((i=1;i<=$MAX_MASTER;i++));
  do
    servicio="${SERVICES_NAME_MASTER}${i}"
    echo "[NODO $i]" && sleep 1.5

    # host con estrategia en modo cadena/anillo
    if [[ $i -eq $MAX_MASTER ]]; then
      host_fuente="$HOST_MASTER"1
    else
      host_fuente="${HOST_MASTER}$(( i + 1 ))"
    fi

    # Nombre del canal para iniciar la replicación
    channel=master_"$i"

    echo "  => Cargando archivo de configuración my.cnf..."
    $DIR_BINS/subir_archivo.sh "$servicio" "$FILE_MY_CONF" "/etc/my.cnf" "   =>" # $SERVICE $PATH_HOST $PATH_CONTAINER $STDOUT_PREFIX
    echo "  => Se configura la propiedad \"auto_increment_offset\" con el valor: $i "
    $DIR_BINS/modificar_archivo_en_contenedor.sh "$servicio" "auto_increment_offset" "$i" "/etc/my.cnf" "0" "   =>" "0" # $SERVICE $PROPIEDAD $VALOR $RUTA_ARCHIVO $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX $DESCOMENTAR_PREVIAMENTE[OPTIONAL:0|1]

    if [[ $(verificar_caso "$?") -eq 1 ]]; then 
      SE_CARGO_MY_ALL_DB=0
    fi

    # Se carga el usuario encargado de replicación (si no se realizó en otra ocasión)
    if [[ $se_configuro_usuario_rep -eq 0 ]]; then
      echo "  => Creando usuario encargado de la replicación..."
      $DIR_BINS/realizar_query_contenedor.sh "$servicio" "SOURCE /scripts/sql/usuario_rep_maestro_esclavo.sql;" "   =>" # $SERVICIO $ACCION $THROW_EXIT_ON_FAILURE[esta fallando, se ignora] $STDOUT_PREFIX[OPTIONAL]

      if [[ $(verificar_caso "$?") -eq 1 ]]; then 
        SE_CARGO_USER_ALL_DB=0
      fi
    
      # Se configura los parámetros de replicación
      echo "  => Configurando parámetros de replicación..."
 
      # Se actualiza el SOURCE_HOST
      $DIR_BINS/modificar_archivo_en_contenedor.sh "$servicio" "  SOURCE_HOST" "'$host_fuente'," "/scripts/sql/conf_master_channel.sql" "0" "    =>"  "0" # $SERVICE $PROPIEDAD $VALOR $RUTA_ARCHIVO $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX $DESCOMENTAR_PREVIAMENTE[OPTIONAL:0|1]      
      # Se actualiza el nombre del canal (no se utiliza modificar_archivo_en_contendor ya que espera una propiedad y un igual)
      docker exec -ti "$servicio" bash -c "sed -i \"s/^  FOR CHANNEL ;/  FOR CHANNEL '$channel';/\" \"/scripts/sql/conf_master_channel.sql\""
      $DIR_BINS/verificar_salida.sh "$?" "1" "   =>" # $STDOUT $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX[OPTIONAL]

    fi

  done

  echo ""
  echo "[Reiniciando nodos]"
  # Se reinicia los nodos para ejecutar la configuración provista
  for ((i=1;i<=$MAX_MASTER;i++));
  do
    servicio="$SERVICES_NAME_MASTER"$i
    docker compose restart $servicio && sleep 1
  done
  
  echo ""

  # Se deja constancia de que se configuró el usuario para cada master
  if [[ $se_configuro_usuario_rep -eq 0 ]]; then
    if [[ $SE_CARGO_USER_ALL_DB -eq 1 ]]; then
      sed -i "s/^CONF_REP_USER=[^ ]*/CONF_REP_USER=1/" "$FILE_CONF"
    else
      echo "ERROR ::: No se pudo cargar el usuario encargado de la replicación en alguno de los nodos!"
    fi
  fi 

  if [[ $SE_CARGO_MY_ALL_DB -eq 1 ]]; then
    sed -i "s/^CONF_MY_DB=[^ ]*/CONF_MY_DB=1/" "$FILE_CONF"
  else
    echo "ERROR ::: No se pudo cargar el archivo de configuración my.cnf en alguno de los nodos!"
  fi

  sleep 30

  echo "  => Estableciendo los parámetros de replicación en cada nodo..."
  # Se establece los parámetros de replicación
  for ((i=1;i<=$MAX_MASTER;i++));
  do
    servicio="$SERVICES_NAME_MASTER"$i
    $DIR_BINS/realizar_query_contenedor.sh "$servicio" "SOURCE /scripts/sql/conf_master_channel.sql;" "   =>" 
  done 

  # Se vuelve al valor por defecto la propiedad auto_increment_increment
  sed -i "s/^auto_increment_increment=[^ ]*/auto_increment_increment=2/" "$FILE_MY_CONF"

  echo "[FIN CONFIGURACION]"
}


########################################################################################################################
##################################################### Scope GLOBAL ####################################################
########################################################################################################################

TYPE=$1
if [[ -z $TYPE ]] || [[ $TYPE != "MAESTRO-MAESTRO" ]] && [[ $TYPE != "CIRCULAR" ]]; then
  echo "INFO ::: No se proporcionó el tipo de topología a configurar ('CIRCULAR' ó 'MAESTRO-MAESTRO'). Por defecto se tomará 'Maestro-Maestro'!"
  TYPE=MAESTRO-MAESTRO
fi

DIR_UTILS=$(dirname "$(realpath "$0")")
DIR_BINS=$DIR_UTILS/bins

# Directorio del Proyecto
DIR_PROYECTO=$DIR_UTILS/..

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

DIR_MY_CONF=$DIR_PROYECTO/data/mysql/conf/maestro-maestro
FILE_MY_CONF=$DIR_MY_CONF/my.cnf

DIR_CONF_CONTAINER=/etc

DIR_SCRIPT_SQL=$DIR_PROYECTO/$(grep '^DIR_SCRIPT_SQL=' $FILE_CONF | cut -d'=' -f2)
DIR_SCRIPT_SQL_CONTAINER=$(grep '^DIR_SCRIPT_CONTAINER=' $FILE_CONF | cut -d'=' -f2)

# Nombre del servicio master en docker
SERVICES_NAME_MASTER=$(grep '^SERVICES_NAME_MASTER=' $FILE_CONF | cut -d'=' -f2)

# Nombre del HOST 
HOST_MASTER=$(grep '^HOST_MASTER=' $FILE_CONF | cut -d'=' -f2)

## Cantidad de nodos maestros

# Topología tipo maestro-maestro, se necesitan solo 2 nodos maestros.
if [[ $TYPE == "MAESTRO-MAESTRO" ]]; then
  MAX_MASTER=2
else #topología de tipo circular, se necesitan 2 ó mas nodos maestros
  MAX_MASTER=$(grep '^MAX_MASTER=' $FILE_CONF | cut -d'=' -f2)
fi

iniciar_configuracion_maestro-maestro

exit 0
