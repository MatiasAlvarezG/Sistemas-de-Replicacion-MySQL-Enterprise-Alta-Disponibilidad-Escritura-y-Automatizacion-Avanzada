#!/bin/bash

# conf_nivel_semi_sync.sh
# ARG $SET_TIMEOUT[OPTIONAL] SET_REPLICA_COUNT[OPTIONAL]

resetear_servicios(){
  # Se resetean todos los servicios
  $DIR_BINS/resetear_servicio.sh "$SERVICES_NAME_MASTER" "$MAX_MASTER" "1" "Maestros" "  =>"  # $NAME_SERV $CUANTOS_REINICIAR $SHOW_MSG[1|0] $TYPE_SERV[OPTIONAL:'Maestro/s'|'Esclavo/s'] $STDOUT_PREFIX[OPTIONAL] 
  
  # A excepción de la topología maestro-maestro y circular que no tiene esclavo el resto se resetea
  if [[ $(grep '^REP_M_M=' $FILE_CONF | cut -d'=' -f2) -eq 0 ]] && [[ $(grep '^REP_C=' $FILE_CONF | cut -d'=' -f2) -eq 0 ]] ; then
    $DIR_BINS/resetear_servicio.sh "$SERVICES_NAME_SLAVE" "$MAX_SLAVE" "1" "Esclavos" "  =>"
  fi
}

modificar_valor(){
  # ARGs $SERVICE $PROPIEDAD $PROP_SIN_COMENTAR $VALOR $STDOUT_PREFIX
  # ej: modificar_valor "# rpl_semi_sync_source_enabled" "rpl_semi_sync_source_enabled" "ON" "  =>"

  SERVICE=$1
  PROPIEDAD=$2
  PROP_SIN_COMENTAR=$3
  VALOR=$4
  STDOUT_PREFIX=$5

  docker exec -ti $SERVICE bash -c "sed -i \"s/^$PROPIEDAD=[^ ]*/$PROP_SIN_COMENTAR=$VALOR/\" \"/etc/my.cnf\""

  $DIR_BINS/verificar_salida.sh "$?" "0" "$STDOUT_PREFIX" # $STDOUT $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX
}

configurar(){

  # Se configura SOURCE
  for ((i=1;i<=$MAX_MASTER;i++));
  do
    servicio="${SERVICES_NAME_MASTER}${i}"
    if [[ $(grep '^REP_GR=' $FILE_CONF | cut -d'=' -f2) -eq 1 ]]; then
      MODIFICACION="group_replication.so;semisync_source.so"  
      $DIR_BINS/modificar_archivo_en_contenedor.sh "$servicio" "plugin_load_add" "$MODIFICACION" "/etc/my.cnf" "0" "  =>" "0" # $SERVICE $PROPIEDAD $VALOR $RUTA_ARCHIVO $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX $DESCOMENTAR_PREVIAMENTE[OPTIONAL:0|1]      
    else 
      $DIR_BINS/modificar_archivo_en_contenedor.sh "$servicio" "# plugin_load_add" "semisync_source.so" "/etc/my.cnf" "0" "  =>" "1"

      # Se resetea el servicio antes de continuar con las configuraciones
       echo "  => Reseteando $servicio para configurar plugin..."
       docker compose restart $servicio && sleep 10

    fi

    # Se activa rpl_semi_sync_source_enabled en la fuente
    modificar_valor "$servicio" "# rpl_semi_sync_source_enabled" "rpl_semi_sync_source_enabled" "ON" "  =>"

    # Se configura rpl_semi_sync_source_timeout en la fuente
    modificar_valor "$servicio" "# rpl_semi_sync_source_timeout" "rpl_semi_sync_source_timeout" "$TIMEOUT" "  =>"
    
    # Se configura rpl_semi_sync_source_wait_for_replica_count en la fuente
    modificar_valor "$servicio" "# rpl_semi_sync_source_wait_for_replica_count" "rpl_semi_sync_source_wait_for_replica_count" "$DEFAULT_REPLICA_COUNT" "  =>"

  done

  # Se configura REPLICA
  for ((i=1;i<=$MAX_SLAVE;i++));
  do
    servicio="${SERVICES_NAME_SLAVE}${i}"
    if [[ $(grep '^REP_GR=' $FILE_CONF | cut -d'=' -f2) -eq 1 ]]; then
      MODIFICACION="group_replication.so;semisync_source.so"
      $DIR_BINS/modificar_archivo_en_contenedor.sh "$servicio" "plugin_load_add" "$MODIFICACION" "/etc/my.cnf" "0" "  =>" "0" # #$SERVICE $PROPIEDAD $VALOR $RUTA_ARCHIVO $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX $DESCOMENTAR_PREVIAMENTE[OPTIONAL:0|1]    
     else
       $DIR_BINS/modificar_archivo_en_contenedor.sh "$servicio" "# plugin_load_add" "semisync_source.so" "/etc/my.cnf" "0" "  =>" "1"
    fi

    if [[ $ES_SOURCE_Y_REPLICA -eq 1 ]]; then
      modificar_valor "$servicio" "# rpl_semi_sync_source_enabled" "rpl_semi_sync_source_enabled" "ON" "  =>"
      modificar_valor "$servicio" "# rpl_semi_sync_source_timeout" "rpl_semi_sync_source_timeout" "$TIMEOUT" "  =>"
      modificar_valor "$servicio" "# rpl_semi_sync_source_wait_for_replica_count" "rpl_semi_sync_source_wait_for_replica_count" "$DEFAULT_REPLICA_COUNT" "  =>"
    else
      modificar_valor "$servicio" "# rpl_semi_sync_source_enabled" "rpl_semi_sync_source_enabled" "ON" "  =>"
    fi
  done

  # Se resetean todos los servicios 
  resetear_servicios && sleep 20
}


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

# Nombre del servicio master y slave en docker
SERVICES_NAME_MASTER=$(grep '^SERVICES_NAME_MASTER=' $FILE_CONF | cut -d'=' -f2)
SERVICES_NAME_SLAVE=$(grep '^SERVICES_NAME_SLAVE=' $FILE_CONF | cut -d'=' -f2)

# Nombre del HOST 
HOST_MASTER=$(grep '^HOST_MASTER=' $FILE_CONF | cut -d'=' -f2)
HOST_SLAVE=$(grep '^HOST_SLAVE=' $FILE_CONF | cut -d'=' -f2)

## Cantidad de nodos

# Topología Maestro-Maestro
if [[ $(grep '^REP_M_M=' $FILE_CONF | cut -d'=' -f2) -eq 1 ]]; then
  MAX_MASTER=2
  MAX_SLAVE=0
  # Determina que un nodo es bidireccional
  ES_SOURCE_Y_REPLICA=1 #0

# Topología Maestro Esclavo
elif [[ $(grep '^REP_M_E=' $FILE_CONF | cut -d'=' -f2) -eq 1 ]]; then
  MAX_MASTER=1
  MAX_SLAVE=$(grep '^MAX_SLAVE=' $FILE_CONF | cut -d'=' -f2)
  ES_SOURCE_Y_REPLICA=0

# Topología por Grupo
elif [[ $(grep '^REP_GR=' $FILE_CONF | cut -d'=' -f2) -eq 1 ]]; then
  MAX_MASTER=1 
  MAX_SLAVE=$(grep '^MAX_SLAVE=' $FILE_CONF | cut -d'=' -f2)
  ES_SOURCE_Y_REPLICA=1

# Topología Circular
elif [[ $(grep '^REP_C=' $FILE_CONF | cut -d'=' -f2) -eq 1 ]]; then
  # Recordemos que por diseño se utiliza un solo "maestro"
  MAX_MASTER=$(grep '^MAX_MASTER=' $FILE_CONF | cut -d'=' -f2)
  MAX_SLAVE=0
  ES_SOURCE_Y_REPLICA=1

else 
  echo "ERROR ::: No hay ninguna topologia configurando... abortando..." 
  exit 1
fi


# Se obtiene valores por defecto s no se pasaron argumentos
if [[ $(grep '^TYPE_SYNC=' $FILE_CONF | cut -d'=' -f2) == "semi-sync" ]]; then
  DEFAULT_TIMEOUT=10000
  DEFAULT_REPLICA_COUNT=1

elif [[ $(grep '^TYPE_SYNC=' $FILE_CONF | cut -d'=' -f2) == "sync" ]]; then
  DEFAULT_TIMEOUT=10000
  # Se configura según la cantidad de nodos
  if [[ $(grep '^REP_M_E=' $FILE_CONF | cut -d'=' -f2) -eq 1 ]]; then
    DEFAULT_REPLICA_COUNT=$MAX_SLAVE
  elif [[ $(grep '^REP_M_M=' $FILE_CONF | cut -d'=' -f2) -eq 1 ]]; then
    DEFAULT_REPLICA_COUNT=2
  elif [[ $(grep '^REP_C=' $FILE_CONF | cut -d'=' -f2) -eq 1 ]]; then
    DEFAULT_REPLICA_COUNT=$MAX_MASTER
  else
    DEFAULT_REPLICA_COUNT=$MAX_SLAVE
  fi

else
  echo "INFO ::: El script solo se encarga de configurar los modos 'sync' ó 'semi-sync'. Su configuración (conf.dat) contiene la propiedad TYPE_SYNC=async. Salteando este paso..."
  exit 0
fi

TIMEOUT=$1
REPLICA_COUNT=$2

if [[ -z $TIMEOUT ]]; then
  TIMEOUT=$DEFAULT_TIMEOUT
fi

if [[ -z $REPLICA_COUNT ]]; then
  REPLICA_COUNT=$DEFAULT_REPLICA_COUNT
fi

echo "[CONFIGURANDO NIVEL DE SINCRONIZACION]"
configurar 

exit 0
