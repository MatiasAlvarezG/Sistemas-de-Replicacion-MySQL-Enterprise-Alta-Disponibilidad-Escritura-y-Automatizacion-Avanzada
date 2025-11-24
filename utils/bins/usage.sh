#!/bin/bash
# usage.sh

# Mensaje de uso para ejecutar_proyecto.sh

printf "Para ejecutar el proyecto puede utilizar los siguiente flag para pasar los parámetros:
	-B : Construye todos los servicios. Debe hacerse la primera vez.
	-d : Detiene y remueve todos los contenedores. No elimina Volúmenes.
	-D : Detiene y remueve todos los contendores. Elimina los volúmenes.
	-S : Detiene todos los contenedores. No elimina ningún dato.
        -A : Inicia todos los servicios MySQL (definidos por MAX_MASTER y MAX_SLAVE) pero sin ninguna configuración.
        -m : Inicia replicación maestro-esclavo.
        -M : Inicia replicación maestro-maestro [2 nodos].
        -c : Inicia replicación circular [Multimaestro > 2 nodos].
        -g : Inicia replicación en grupo.
        -l : Iniciar la capa de monitoreo [Prometheus+Grafana+Cadvisor].
        -L : Detener la capa de monitoreo.
	-h : Abre el modo de uso.

	No olvide que el script interactúa con la configuración del archivo 'conf.dat'. 
        Puede cambiar los valores de algunas propiedades identificadas para cambiar la ejecución del script.
        El archivo de configuración se encuentra en $DIR_PROYECTO/data/mysql/conf/conf.dat.
        En el futuro se prevé moverla a $DIR_PROYECTO/utils.

	Ejemplo de uso y información: 
		(1) ./ejecutar_proyecto.sh -B : Construye todos los servicios.
		(2) ./ejecutar_proyecto.sh -S : Se detiene todos los servicios.
		(3) ./ejecutar_proyecto.sh -d : Se elimina los contenedores.
		(4) ./ejecutar_proyecto.sh -D : Se elimina los contenedores y los volumenes asociados.
		(5) ./ejecutar_proyecto.sh -m : Se inicia MySQL con la topología Maestro-Esclavo.
			Debe tener configurado por lo menos la propiedad MAX_MASTER=1 Y MAX_SLAVE>=1
		(6) ./ejecutar_proyecto.sh -M : Se inicia MySQL con la topología Maestro-Maestro.
			Debe tener configurado por lo menos la propiedad MAX_MASTER=2
		(7) ./ejecutar_proyecto.sh -c : Se inicia MySQL con la topología Circular/En Anillo.
			Debe tener configurado por lo menos la propiedad MAX_MASTER>=2
		(8) ./ejecutar_proyecto.sh -g : Se inicia MySQL con la topología en grupo.
			Puede configurar el tipo (Single-Primary ó Multi-Primary) modificando la propiedad TYPE_REP_GRP en el archivo conf.dat.
			Como mínimo son 3 nodos y máximo 9.
			Por diseño se utiliza el nodo maestro_1 y el resto nodos esclavo_{n}. Si quiere tener 5 nodos debe tener 4 nodos esclavos definidos en docker-compose y MAX_SLAVE=4.
	NOTAS:
            (1) Antes de construir el proyecto utilice ./configurar_proyecto.sh para:
		+ Agregar o quitar nodos a necesidad (no debe haber creado/construido los servicios previamente)
                + Configurar propiedades del archivo de configuración como:
			++ Cantidad de nodos maestros ó esclavos a iniciar (puede iniciar menos cantidades que las creadas, pero debe configurar la primera vez todos los nodos)
                        ++ Tipo de nivel de sincronización [async, semi-sync y sync].
			++ Testeo de la topología luego de iniciarla.
			++ Configurar nombre de los servicios para cada tipo de nodo y nombres de HOST (importante: actualice los nuevos nombres en docker-compose.yml).
			++ Configuración del nivel semi-sync.
                Para ver todas las opciones y su forma de interacción utilice: ./configurar_proyecto.sh --help .
	    (2) Tenga en cuenta que cambiar de una a otra topología de replicación es necesario formatear los servicios y configurar la nueva topología.
            (3) Definir el nivel de replicación (síncrono, asíncrono ó semi-síncrono) en el archivo de configuración.
		Debe modificarse antes de construir los servicios (si no, deberá formatear), esto es así porque ./ejecutar_proyecto [-D|-d], restablece a nivel async en conf.dat.
		Tener en cuenta que MySQL no soporta el nivel síncrono, se intenta simular el mismo con algunas opciones de semi-sync.
                Esto generará que eventualmente los nodos se vuelvan a un nivel asíncrono. 
                En un futuro se actualizará el proyecto para manejar este nivel a través de MySQL Percona ó MySQL Galera.\n
            (4) MySQL Router solo esta funcional para la topología de replicación en grupo. 
                La configura manualmente la topología y luego se agrega a un cluster InnoDB para utilizarse con MySQL Router (ya que es obligatorio) a traves de MySQL AdminAPI.
                Se puede configurar el uso o no uso de MySQL Router con la propiedad USE_MYSQL_ROUTER=1 en conf.dat
"

