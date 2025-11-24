# **Sistemas de Replicación MySQL Enterprise: Alta Disponibilidad, Escritura y Automatización Avanzada**

Buenas a todos, bienvenidos a otro proyecto más de ingeniería de datos, esta vez enfocado a bases de datos distribuidas donde hablaremos, aprenderemos e implementaremos distintas estrategias de replicación para aumentar la disponibilidad, la redundancia, la tolerancia a fallo y gestión de escalabilidad a necesidad.           

> [!TIP]    
> El proyecto esta enfocado para organizaciones que dependen de bases de datos críticas que enfrentan desafíos operativos severos en gestión de alta disponibilidad y escalabilidad.     
> Las configuraciones manuales de replicación consumen horas de especialistas y son propensas a errores humanos que generan downtime costoso.   
> La falta de automatización en failover y recuperación ante desastres impacta directamente la continuidad del negocio, mientras la incapacidad para escalar dinámicamente limita el crecimiento y adaptación a demandas fluctuantes.   
> Sistemas legacy sin monitoreo unificado imposibilitan la detección temprana de problemas, generando pérdidas financieras por interrupciones no planificadas y afectando la experiencia del usuario final.   

Veremos los fundamentos de replicación en bases de datos y sus distintas características como topologías, nivel de sincronización, alcance, direccionalidad, métodos de replicación, entre otros detalles, junto a los casos de usos para cada modelo y sus ventajas y desventajas.       

Luego, llevaremos a la práctica estos conceptos a través del diseño, creación y gestión de arquitecturas de replicación avanzadas, donde gestionaremos los cluster de dos formas:  manual y gestionados por MySQL, este segundo a través de MySQL Router, AdminAPI e InnoDB Cluster, ambas formas otorgando alta disponibilidad y tolerancia a fallos.           
Implementaremos soluciones eficientes, robustas y completamente automatizadas mediante scripts parametrizados donde también se proveera de una solución que permite la gestión de versiones y recuperación ante fallos.      

Además, desarrollaremos una capa de monitoreo en tiempo real con Prometheus, Cadvisor y Grafana para observar el comportamiento de los sistemas, junto a un framework de testing en Python que valida la consistencia y correcto funcionamiento de cada arquitectura implementada a través de la abstracción de los nodos y de un gestor para los mismos.          
Todo esto nos permitirá crear distintos sistemas robustos, eficientes, escalables, con alta disponibilidad y redundancia para escenarios productivos reales.         

Para profundizar en el contexto empresarial específico y los desafíos técnicos que motivaron este desarrollo, puede consultar la sección de [**Descripción del Proyecto**](#descripción-del-proyecto), donde se presenta un análisis detallado del caso de estudio que fundamenta esta implementación.

> [!TIP]  
> Si es la primera vez que lees alguno de mis proyectos, me presento (caso contrario, puede ir directamente a la [**Tabla De Contenido**](#tabla-de-contenido)).      
> Soy Matías Alvarez, Ingeniero de Datos con experiencia en diseñar e implementar arquitecturas de datos end-to-end.      
> Mi trayectoria abarca desde arquitecturas ETL, Data Warehousing corporativo (CIF, Kimball, Data Vault) hasta plataformas Big Data distribuidas, siempre buscando transformar datos crudos en activos estratégicos con alto impacto medible. También realizo consultorías a pequeñas empresas que quieren empezar a gestionar su infraestructura de datos o mejorar lo ya realizado.   
> No solo he realizado soluciones con enfoque corporativo, también he realizado modelados de datos para juegos móviles y dado clases particulares para materias de programación, donde he guiado a estudiantes no solo hacia la comprensión de conceptos técnicos, sino hacia el autoconocimiento de sus propios procesos de aprendizaje, capacitándolos para alcanzar sus metas académicas y desarrollar una base sólida para su crecimiento profesional continuo.   
>   
> Considero que para entender un poco mejor mis proyectos es importante entender mi filosofía en este mundo de data engineering.   
> Para mí, la ingeniería de datos va más allá de ETLs y transformaciones.    
> Es un ejercicio de creatividad técnica metódica donde cada componente arquitectónico debe cumplir tres principios fundamentales:
> - Resolución Elegante de Problemas:     
>   No se trata solo de mover datos, sino de diseñar soluciones que escalen, se mantengan y evolucionen.    
>   Desafíos de performance, requisitos de latencia, calidad de los datos, entre otros son una oportunidad para innovar dentro de parámetros técnicos sólidos.
> - Linaje como Narrativa:     
>   El recorrido de los datos desde su origen hasta el insight accionable cuenta una historia.    
>   Documento meticulosamente cada transformación porque entiendo que la transparencia en el procesamiento es lo que convierte datos en información confiable.    
> - La Belleza de los Detalles:    
>    Esas pequeñas decisiones que a primera vista parecen insignificantes como una política de caching, una estrategia de indexación, un algoritmo de deduplicación, son las que en conjunto determinan si una arquitectura es meramente funcional o realmente excepcional.
>   
> Otra cosa que te encontrarás en mis proyectos es la forma de realizarlos, notarás que la documentación es tan importante como el código mismo.       
> He navegado por muchos repositorios que se limitaban a ser "un puñado de código" donde eran funcionales técnicamente, pero mudos narrativamente.     
> No revelaban el razonamiento detrás de las decisiones, no explicaban el "por qué" de cada arquitectura, el cómo se resolvieron los desafíos de rendimiento, o el para qué de cada transformación de datos.     
> Me parece paradójico que en una era con herramientas que facilitan más que nunca que "hablemos el mismo idioma técnico", parece que nos estamos alejando del significado detrás del código.     
> Por eso en cada proyecto me esfuerzo por:      
> - Contextualizar el problema de negocio antes de presentar la solución técnica.     
> - Realizar una implementación teórica fundamental relacionado a los temas de interés del proyecto que puede ser al inicio o en la sección especifica de una tecnología.       
>  Para evitar redundancias simplemente se hace una única vez en el proyecto más representativo, y utilizo etiquetas !TIP para referenciarlos cruzadamente, evitando redundancias y garantizando coherencia.    
> - Implementar una tabla de contenido que le permita observar lo realizado en el proyecto y le permita ir a la sección de su interés.     
> - Exponer mi proceso de pensamiento: por qué esta tecnología, por qué este enfoque.
> - Incluir evidencias visuales del funcionamiento para diferentes audiencias porque sé que no todos podrán o querrán clonar y ejecutar el código.     
> - Trazar el linaje completo desde el dato crudo hasta el insight accionable con transparencia y rigor.
> - Mencionar los aciertos, desaciertos, soluciones funcionales antes que elegantes (como excepción) y los desafíos superados.       
>    
> En cada uno de mis proyectos hay una historia de resolución de problemas donde los datos son el protagonista.    
> Siéntete libre de explorar, y ojalá encuentres tanto valor en leer estos proyectos como yo en crearlos.    


> [!IMPORTANT]
> 1)      
> En general, mis proyectos están enfocados en dos partes: una teórica donde me centro en aquellos detalles de interés del proyecto y otra práctica donde se aplican esos conceptos.   
> Si no te interesa leer la parte teórica, no te preocupes, existe una tabla de contenido donde puedes saltar directamente a la parte práctica o a cualquier sección de tu interés.  
> 2)     
> GitHub presenta limitaciones en la carga de imágenes en READMEs.       
> Esto hace que no se puedan visualizar todas las fotos del proyecto, que son un complemento importante para explicar y desarrollar el mismo.        
> Mi solución fue cargarlas a un servicio de hosting externo y utilizar las URLs para incrustarlas en el README.     
> Esto hace que las imágenes funcionen en su mayoría pero hay algunos pocos casos donde se visualiza con pequeñas porciones de fondos blancos.       
> Para esos casos, puede abrir la imagen en una nueva pestaña.    
> Se deja un link en la parte inferior o superior de la imagen bajo la leyenda "Link Imagen".    
> En el caso que se borraran las imagenes desde el host puede buscar su versión análoga en la carpeta de imágenes/images.
> Véra que la parte final de la URL tiene definido el mismo nombre en la carpeta en cuestión.
>
> Mi recomendación es descargar el proyecto y visualizar el README usando una función de previsualización, por ejemplo en Visual Studio Code puede utilizar CTRL+SHIFT+V o su correspondiente combinación definida, de esta forma podrá visualizar todo el contenido y probar el proyecto.
>   
> Encontrará que en el README tendrá dos versiones de carga de imágenes:        
> - Una comentada que hace referencia a la versión en ./images.     
> - La utilizada que hace referencia a la URL externa de la imagen.         
>     
> Puede utilizar la versión local en caso que la segunda opción falle o no tenga internet.

## **Tabla de Contenido**
- [**Descripción Del Proyecto**](#descripción-del-proyecto)
- [**Componentes Principales Del Proyecto**](#componentes-principales-del-proyecto)
- [**Arquitectura Del Proyecto**](#arquitectura-del-proyecto)
- [**Arquitectura de carpetas**](#arquitectura-de-carpetas)
- [**Marco Teórico Necesario Para El Proyecto**](#marco-teórico-necesario-para-el-proyecto)
  - [**Replicación**](#replicación)
    - [**Componentes Clave**](#componentes-claves)
    - [**Fundamentos**](#fundamentos-de-la-replicación-de-bases-de-datos)
      - [**Topologías**](#topologías)
        - [**Maestro-Esclavo**](#replicación-maestro-esclavo-master-slave)
        - [**Maestro-Maestro**](#replicación-maestro-maestro-master-master)
        - [**Circular** ](#replicación-circular)
        - [**Replicación de Grupo**](#replicación-de-grupo-group-replication)
            - [**Single-Primary**](#replicación-de-grupo-group-replication)
            - [**Multi-Primary**](#replicación-de-grupo-group-replication)
      - [**Direccionalidad**](#direccionalidad)
        - [**Unidireccional**  ](#direccionalidad)
        - [**Bidireccional**  ](#direccionalidad)
        - [**Multidireccional**](#direccionalidad)
      - [**Nivel de sincronización**](#nivel-de-sincronización)
        - [**Sincrónico**  ](#nivel-de-sincronización)
        - [**Asincrónico**  ](#nivel-de-sincronización)
        - [**Semi-Síncrono**  ](#nivel-de-sincronización)
      - [**Método de replicación**](#método-de-replicación)
        - [**Basada en Registros de Transacciones**](#método-de-replicación)
          - [**Statement-Based**](#método-de-replicación)
          - [**Row-Based**](#método-de-replicación)
          - [**Mixed**](#método-de-replicación)
        - [**Basado en GTID**](#método-de-replicación)
  - [**Consistencias para sistemas distribuidos**](#consistencias-para-sistemas-distribuidos)
    - [**Fuerte** ](#consistencias-para-sistemas-distribuidos)
    - [**Eventual**](#consistencias-para-sistemas-distribuidos)
    - [**Causal**](#consistencias-para-sistemas-distribuidos)
    - [**De Lectura-Escritura**](#consistencias-para-sistemas-distribuidos)
    - [**Linealizable**](#consistencias-para-sistemas-distribuidos)
    - [**FIFO**](#consistencias-para-sistemas-distribuidos)
    - [**Secuencial**](#consistencias-para-sistemas-distribuidos)
- [**MySQL**](#mysql)
  - [**Archivo de configuración y Plugins**](#archivo-de-configuración-y-plugins)
    - [**my.cnf**](#mycnf)
    - [**Plugins** ](#plugins)
  - [**Bin-Log**](#bin-log)
    - [**Tipos de BinLogs en MySQL** ](#tipos-de-binlogs-en-mysql)
      - [**BinLog de eventos de consulta**](tipos-de-binlogs-en-mysql)
      - [**BinLog de eventos de transacciones**](tipos-de-binlogs-en-mysql)
      - [**BinLog de eventos de fila**](tipos-de-binlogs-en-mysql)
    - [**Formatos de BinLogs**  ](#formatos-de-binlogs)
      - [**Statement-based logging (SBL)**](#formatos-de-binlogs)
      - [**Row-based logging (RBL)**](#formatos-de-binlogs)
      - [**Mixed-based logging (MBL)**](#formatos-de-binlogs)
    - [**Arquitectura del bin-log**](#arquitectura-del-bin-log)
    - [**Consultar Bin-Log**](#consultar-bin-log)
  - [**GTID**](#gtid)
    - [**Arquitectura de GTID**](#arquitectura-de-gtid)
    - [**Consultar GTID**](#consultar-gtid)
  - [**Relación y Diferencias entre Bin-Log y GTID**](#relación-y-diferencias-entre-bin-log-y-gtid)
  - [**Canales de replicación**](#canales-de-replicación)
  - [**Credenciales**](#credenciales)
  - [**MySQL Replication Group**](#mysql-replication-group)
    - [**Replicación Multicanal** ](#mysql-replication-group)
    - [**Consenso y Quórum**](#mysql-replication-group)
    - [**Tolerancia a Fallos**](#mysql-replication-group)
      - [**Auto-Failover**](#mysql-replication-group)
      - [**Split-Brain**](#mysql-replication-group)
    - [**Requerimientos**](#requerimientos)
      - [**Infraestructura**](#infraestructura)
      - [**Configuración de la instancia del servidor**](#configuración-de-la-instancia-del-servidor-mycnf)
  - [**AdminAPI**](#adminapi)
  - [**InnoDB Cluster**](#innodb-cluster)
  - [**MySQL Router**](#mysql-router)
- [**Implementación de los modelos de replicación en MySQL**](#implementación-de-los-modelos-de-replicación-en-mysql)
  - [**Abstracción General**](#abstracción-general)
    - [**Configuración del My.cnf**](#abstracción-general)
    - [**Creación Usuario Replicador**](#abstracción-general)
    - [**Configuración Parámetros De Replicación**](#abstracción-general)
    - [**Bootstrapping**](#abstracción-general)
    - [**Nivel de sincronización**](#abstracción-general)
  - [**Implementación Manual**](#implementación-manual)
    - [**Replicación Maestro-Esclavo (Master-Slave)**](#replicación-maestro-esclavo-master-slave-1)
      - [**Creación del usuario encargado de la replicación en cada servidor**](#replicación-maestro-esclavo-master-slave-1)
      - [**Se configura y carga my.cnf para cada nodo**](#replicación-maestro-esclavo-master-slave-1)
      - [**Se configura los parámetros de replicación basados en bin-logs**](#replicación-maestro-esclavo-master-slave-1)
      - [**Se realiza el Bootstrapping**](#replicación-maestro-esclavo-master-slave-1)
      - [**Cambiar nivel de sincronización**](#replicación-maestro-esclavo-master-slave-1)
    - [**Replicación Maestro-Maestro (Master-Master)**](#replicación-maestro-maestro-master-master-1)
      - [**Creación del usuario encargado de la replicación en cada servidor**](#replicación-maestro-maestro-master-master-1)
      - [**Se configura y carga my.cnf para cada nodo**](#replicación-maestro-maestro-master-master-1)
      - [**Se configura los parámetros de replicación para cada nodo**](#replicación-maestro-maestro-master-master-1)
      - [**Reiniciar**](#replicación-maestro-maestro-master-master-1)
      - [**Bootstrapping**](#replicación-maestro-maestro-master-master-1)
    - [**Replicación Circular**](#replicación-circular-1)
    - [**Replicación de Grupo (Group Replication)**](#replicación-de-grupo-group-replication-1)
      - [**Configuración General my.cnf**](#replicación-de-grupo-group-replication-1)
      - [**Modo Single-Primary**](#modo-single-primary)
        - [**Cargar y configurar my.cnf**](#modo-single-primary)
        - [**Se reinicia cada nodo**](#modo-single-primary)
        - [**Crear usuario replicador**](#modo-single-primary)
        - [**Configurar parámetros de replicación en cada nodo**](#modo-single-primary)
        - [**Bootstrapping**](#modo-single-primary)
        - [**Verificar grupo de replicación**](#modo-single-primary)
      - [**Modo Multi-Primary**](#modo-multi-primary)
        - [**Cargar y configurar my.cnf**](#modo-multi-primary)
        - [**Bootstrapping**](#modo-multi-primary)
        - [**Verificar grupo de replicación**](#modo-multi-primary)
- [**Automatización Del Proyecto**](#automatización-del-proyecto)
  - [**Definición de los servicios: docker-compose.yml**](#definición-de-los-servicios-docker-composeyml)
    - [**Orden de los servicios**](#orden-de-los-servicios)
    - [**Reglas y lógicas de diseño**](#reglas-y-lógicas-de-diseño)
      - [**Valores De Los Puertos**](#reglas-y-lógicas-de-diseño)
      - [**Valores De Los Server-id**](#reglas-y-lógicas-de-diseño)
    - [**Lógica De Nombres**](#lógica-de-nombres)
  - [**Python**](#python)
    - [**Abstracciones Necesarias**](#abstracciones-en-python)
      - [**Enums**](#enums)
        - [**NodeType**](#enums)
        - [**TopologyType**](#enums)
        - [**DataSyncType**](#enums)
      - [**Métodos de utilidades**](#métodos-de-utilidades)
        - [**get_conf(ruta_conf, patrones)**](#métodos-de-utilidades)
        - [**obtener_ip_contenedor(nombre_contenedor)**](#métodos-de-utilidades)
    - [**Implementación**](#nodemysql)
      - [**NodeMySQL**  ](#nodemysql)
      - [**NodeManager**](#nodemanager)
    - [**Tests**](#tests)
      - [**NodeMySQL**](#pruebas-para-nodemysql)
        - [**Conexión y Desconexión**](#pruebas-para-nodemysql)
        - [**Operaciones CRUD**](#pruebas-para-nodemysql)
        - [**Validación de Datos**](#pruebas-para-nodemysql)
      - [**NodeManager**](#pruebas-para-nodemanager)
        - [**Gestión de Nodos**](#pruebas-para-nodemanager)
        - [**Operaciones de Replicación**](#pruebas-para-nodemanager)
        - [**Pruebas de Consistencia**](#pruebas-para-nodemanager)
      - [**Topologías**](#pruebas-para-las-topologías)
        - [**Test de Estado en Línea**](#pruebas-para-las-topologías)
        - [**Test de Consistencia de Datos**](#pruebas-para-las-topologías)
        - [**Test de Inserción de Datos**](#pruebas-para-las-topologías)
  - [**Capa de monitoreo**](#capa-de-monitoreo)
    - [**Prometheus**](#capa-de-monitoreo)
    - [**Grafana**](#capa-de-monitoreo)
    - [**Cadvisor**](#capa-de-monitoreo)
- [**Ejecución y Configuración del proyecto**](#ejecución-y-configuración-del-proyecto)
  - [**Estructura de mis scripts en BASH**](#estructura-de-mis-scripts-en-bash)
  - [**Configuración (configurar_proyecto.sh)**](#configuración-configurar_proyectosh)
    - [**Interacción**](#interacción)
      - [**Intuitiva**](#interacción)
        - [**Agregar o Eliminar Nodos**](#configuración-configurar_proyectosh)
        - [**Gestión de Copias de Seguridad**](#configuración-configurar_proyectosh)
        - [**Configuración de Propiedades**](#configuración-configurar_proyectosh)
      - [**A través de argumentos**](#interacción)
  - [**Arquitectura de los archivos de configuración: conf.dat y bk.dat**](#arquitectura-de-los-archivos-de-configuración-confdat-y-bkdat)
    - [**conf.dat**](#confdat)
    - [**bk.dat**](#bkdat)
  - [**Ejecución (ejecutar_proyecto.sh)**](#ejecución-ejecutar_proyectosh)
  - [**Uso del script**](#uso-del-script)
  - [**Flujo del script**](#flujo-del-script)
    - [**Maestro-Esclavo**](#maestro-esclavo-ejecutar_proyectosh--m)
    - [**Maestro-Maestro**](#maestro-maestro-ejecutar_proyecto--m)
    - [**Circular**](#circular-ejecutar_proyecto--c)
    - [**Replicación en grupo**](#replicación-en-grupo-ejecutar_proyecto--g)
      - [**Single-Primary**](#single-primary)
      - [**Multi-Primary**  ](#multi-primary)
- [**Instrucciones de Instalación**](#instrucciones-de-instalación)
- [**Sistema utilizado para el proyecto**](#sistema-utilizado-para-el-proyecto)
- [**Conclusión**](#conclusión)
- [**Otros Proyectos**](#otros-proyectos)

## **Descripción del Proyecto**   
El proyecto se enfoca en una organización financiera con operaciones globales cuya infraestructura de bases de datos enfrentaba desafíos críticos de disponibilidad y escalabilidad.    
La empresa manejaba transacciones críticas que requerían acceso continuo a los datos, pero su arquitectura monolítica presentaba puntos únicos de fallo que resultaban en interrupciones costosas durante periodos de alta demanda.  

La compañía opera con sistemas de base de datos centralizados donde las configuraciones manuales de replicación consumían significativos recursos de especialistas y generaban ventanas de mantenimiento extensas.      
La falta de automatización en failover y recuperación ante desastres impactaba directamente la continuidad del negocio, mientras la incapacidad para escalar dinámicamente limitaba la adaptación a demandas fluctuantes de usuarios distribuidos geográficamente.  

Los requerimientos empresariales específicos que demandaban una solución de replicación avanzada incluían garantía de disponibilidad continua para transacciones financieras críticas, capacidad de escalado dinámico para manejar variaciones estacionales en la demanda, recuperación automática ante fallos sin intervención manual, monitoreo en tiempo real para detección proactiva de problemas, consistencia de datos transaccional a través de múltiples nodos, reducción de ventanas de mantenimiento y downtime no planificado, y optimización de costos mediante automatización de procesos manuales.      

La solución implementada consistió en una plataforma enterprise de replicación MySQL que redefine la gestión de bases de datos distribuidas mediante automatización integral.       
Se implementarán cuatro arquitecturas avanzadas de replicación (Maestro-Esclavo, Maestro-Maestro, Circular, Grupo) con capacidades de failover automático y sistema de versionado con snapshots para rollback inmediato y establecimiento de nivel de sincronización(*).  

> [!NOTE]
> El desarrollo de las cuatro topologías de replicación permite un análisis comparativo exhaustivo de sus trade-offs, casos de uso específicos y características de rendimiento.  
> Esta aproximación metodológica proporciona una base sólida para seleccionar la arquitectura óptima según los requisitos particulares de consistencia, disponibilidad y escalabilidad de cada escenario empresarial.  

La arquitectura integró scripts Bash que redujeron despliegues de horas a segundos y eliminaron la mayoría de errores de configuración manual, combinados con un framework Python especializado que aplica patrones de diseño para validación de consistencia transaccional entre nodos.  
El sistema de gestión de ciclo de vida completo automatiza configuración, operación y mantenimiento de clusters, permitiendo escalado dinámico con distribución inteligente de carga y tolerancia a fallos.  

La capa de monitoreo enterprise implementada con Prometheus, Grafana y cAdvisor permite detectar problemas de forma temprana mediante métricas en tiempo real, mientras la integración con MySQL Router, AdminAPI e InnoDB Cluster proporciona enrutamiento inteligente de conexiones y alta disponibilidad automática.  

> [!IMPORTANT]  
> (*) MySQL no admite el nivel de sincronización 'sync', dado que no utilizaré alternativas de MySQL como Percona MySQL o MySQL Galera (que si pueden ofrecer este tipo) se intenta simular un nivel de tipo síncrono a través de propiedades relacionadas al nivel semi-sync.      
> Este intento no es suficiente ni correcto para lograr un nivel síncrono.       

## **Componentes Principales del Proyecto**
  - **MySQL 8.4.3**: Server, Router, Shell y AdminAPI.
  - **Bash** (Versión 5.1.16)
  - **Python 3** (Versión 3.10.12 pero puede utilizarse desde 3.8 a 3.12)
  - **Prometheus** (Versión 3.2.0)
  - **Grafana** (Versión 11.5.2)
  - **Cadvisor** (Versión 0.49.1)
  - **Docker**: Para la creación y gestión de contenedores.

## **Arquitectura del Proyecto**  
El proyecto está diseñado con una arquitectura en capas que combina infraestructura, servicios, automatización, datos y monitoreo para crear un sistema de replicación de bases de datos robusto y escalable.    
En la capa de infraestructura, se utilizan contenedores Docker para ejecutar los servicios de MySQL (maestros y esclavos), Prometheus, Grafana y Cadvisor, lo que permite un despliegue rápido y consistente en cualquier entorno.   
Los servicios de MySQL serán configurados en distintas topologías de replicación, como Maestro-Esclavo, Maestro-Maestro, Circular y Replicación en Grupo, cada una adaptada a diferentes necesidades de disponibilidad y consistencia.    
La capa de automatización, impulsada por scripts en Bash y Python, gestiona la configuración, ejecución y validación del sistema, asegurando que los nodos estén correctamente configurados y que los datos se repliquen de manera consistente.    
Los scripts configurar_proyecto.sh y ejecutar_proyecto.sh permiten agregar o eliminar nodos, configurar topologías y ejecutar pruebas de integración de manera automatizada, entre otras funcionalidades.     
En la capa de datos, se gestionan las bases de datos MySQL y los archivos de configuración, asegurando que la información esté disponible y replicada en todos los nodos.    
Finalmente, la capa de monitoreo, integrada por Prometheus, Grafana y Cadvisor, proporciona visibilidad en tiempo real sobre el estado del sistema, permitiendo detectar y resolver problemas de manera proactiva. 

## **Arquitectura de carpetas**

``` apache
.
├── dockerfiles
│   ├── master
│   ├── prometheus
│   └── slave
├── backups
├── utils
│    ├── bins
│    └── tests
├── data
│   ├── mysql
│   │   ├── conf
│   │   │   ├── cluster
│   │   │   ├── maestro-esclavo
│   │   │   │   └── slave
│   │   │   ├── maestro-maestro
│   │   │   └── vanilla
│   │   └── scripts
│   │       ├── bash
│   │       │   ├── master
│   │       │   └── slave
│   │       ├── js
│   │       │   ├── master
│   │       │   └── slave
│   │       └── sql
│   │           ├── general
│   │           ├── group
│   │           ├── master
│   │           └── slave
│   ├── mysql_router
│   │   └── conf
│   ├── prometheus
│   │   └── conf
│   └── python
│       ├── requirements.txt
│       │   ├── models
│       │   │   └── tests
│       │   └── utils
│       ├── test_topologias
│       └── venv
├── docker-compose.yml
├── configurar_proyecto.sh
└── ejecutar_proyecto.sh
``` 

Donde la carpeta:
- **data**: Almacena información especifica y necesaria para cada servicio.
  - **mysql**: 
      - **conf**:  
      Contiene los archivos de configuración 
        - **my.cnf**: Necesario para cada topología en su correspondiente carpeta.   
        - **conf.dat**: Fundamental para la coherencia y la integridad del proyecto al ser usado en los script modificar_proyecto.sh y ejecutar_proyecto.sh. 
      - **scripts**:     
        Scripts (bash, javascript y sql) necesarios para cada tipo de nodo (maestro y/ó esclavo) para su correcto funcionamiento en cada tipo de topología o caso de uso. 

  - **mysql_router**: Contiene el archivo de configuración necesario para crear y ejecutar MySQL Router.
  - **prometheus**: Contiene el archivo de configuración necesario para crear y ejecutar Prometheus.
  - **python**:      
    Componente clave del proyecto, diseñada para proporcionar automatización, abstracción de la lógica de negocio y pruebas rigurosas que garantizan el correcto funcionamiento del sistema. Permite crear una capa de gestión inteligente que interactúa con los nodos de MySQL, simplifica la configuración de las topologías de replicación y valida la consistencia de los datos. 
    - **src**: Contiene el código fuente principal del proyecto. 
      - **models**:  
        Define las clases que abstraen los nodos de MySQL (NodeMySQL) y su gestión centralizada (NodeManager).    
        También contiene sus correspondientes tests unitarios y de integración para cada una de las abstracciones.
      - **utils**:  
      Proporciona utilidades generales, como la obtención de configuraciones y la gestión de IPs de contenedores.

    - **test_topologias**: Contiene scripts de prueba para validar el funcionamiento de cada topología de replicación.

    - **venv**: Si bien cuando descargue el proyecto la carpeta no se encontrará es necesario que cree un entorno virtual con venv e instale las dependencias necesarias de requirements.txt. 

- **dockerfiles**: Almacena los archivos Dockerfile necesarios para algunos servicios. 

- **utils**:  
  Carpeta que contiene los scripts bash necesarios para ejecutar, configurar y testear el proyecto.   
  En el mismo se encontrará los scripts necesarios para configurar las topologías (conf_repl_{topología}.sh), configurar el nivel de sincronización y arrancar las distintas topologías (bootstrapping_replicacion_{topología}.sh).    
  La carpeta bins contiene un conjunto de scripts necesarios para todos los scripts del proyecto.

- **backups**:  
  Carpeta donde se almacenan los backups del docker-compose.yml.    
  Cada vez que se modifique el docker-compose.yml a través del script "./configurar_proyecto.sh" se creará una copia de seguridad en esta carpeta.   
  Además la misma contiene un archivo de configuración llamado bk.dat que contiene información necesaria para ser recuperada en caso de querer restaurar alguna copia.    
  Esta información es clave para volver al mismo estado de "conf.dat" que era válido con el docker-compose.yml referido.

Archivos de configuración y scripts de interés:
- **Scripts**
  - **configurar_proyecto.sh**:    
    Configura el proyecto gestionando nodos maestros y esclavos en docker-compose.yml (agregando o quitando), modifica conf.dat para almacenar parámetros de ejecución y maneja copias de seguridad (crea y restaura en caso de error o si el cliente lo desea).    
    Se puede usar con flags o interactivamente y es crucial formatear los servicios antes de aplicar cambios relacionados al docker-compose.yml.    
    Se encuentra en la carpeta raíz del proyecto.

  - **ejecutar_proyecto.sh**:    
    Permite construir, destruir, iniciar, apagar y generar las distintas topologías. Todo esto se realiza a través del uso de flags.    
    También permite iniciar la capa de monitoreo (prometheus+grafana+cadvisor).    
    Funciona totalmente con los datos proporcionados en conf.dat. Se encuentra en la carpeta raíz del proyecto.

  - **gestionar_backups.sh**:     
    Crea y restaura copias de seguridad almacenadas en /backups.   
    Es utilizado por el script configurar_proyecto.sh.   
    Cada copia de seguridad generada tiene el patrón: docker-compose_{AAAAMMDDHHMMSS}.yml.    
    Permite restaurar el docker-compose ORIGINAL del proyecto (almacenado bajo el nombre docker-compose_ORIGINAL.yml).    
    Se encuentra en la carpeta /utils/bins.    

- **Archivos de configuración**  
  - **conf.dat**:    
    Archivo de configuración esencial que almacena los parámetros de ejecución y control para interactuar con ejecutar_proyecto.sh.   
    También ofrece información que puede ser de utilidad para el usuario.    
    Se recomienda que se modifique solo con el uso de "configurar_proyecto.sh".   
    Se encuentra en la carpeta "data/mysql/conf".

  - **bk.dat**:     
    Archivo de configuración que almacena las distintas informaciones necesarias para restaurar en conf.dat según cada copia de seguridad.      
    Cada sección contiene el nombre del archivo de referencia con los parámetros a restaurar en conf.dat.      
    Las secciones pueden llevar 3 posibles patrones:    
    - **LAST**: Última copia generada.     
    - **docker-compose_{AAAAMMDDHHMMSS}.yml**: Copias anteriores creadas.    
    - **ORIGINAL**: Datos iniciales del proyecto.   
    Es gestionado únicamente por "gestionar_backups.sh".    
    Se encuentra en la carpeta "./backups".

## **Marco Teórico Necesario Para El Proyecto**  
Como en todos mis proyectos, me gusta incluir una base teórica que acompañe el desarrollo técnico.    
Mi intención no es crear una guía exhaustiva ni sustituir el estudio de documentación oficial, libros o recursos especializados, sino ofrecer un conjunto de fundamentos esenciales que permitan comprender y aprovechar al máximo el proyecto, o al menos establecer una base mínima desde la que todos puedan comenzar.    

En este caso, se explican conceptos clave como topologías de replicación, niveles de sincronización, métodos de replicación, consistencia, alcance, direccionalidad, frecuencia, tolerancia a fallos y recuperación, junto con sus variantes en un proceso de replicación.   
Luego, se profundiza en MySQL, abordando temas como los archivos de configuración, los plugins, los binlogs, los GTID (Global Transaction Identifiers) y los canales de replicación.   
También se explora el ecosistema de MySQL, incluyendo herramientas como MySQL Router, MySQL AdminAPI e InnoDB Cluster, destacando sus partes más relevantes. Una vez cubierta esta base teórica, se avanza hacia la implementación de los distintos modelos de replicación.

Si tu interés se centra únicamente en la implementación práctica de las topologías, puedes dirigirte directamente a la sección "[Implementación de los modelos de replicación en MySQL](#implementación-de-los-modelos-de-replicación-en-mysql)", donde se detalla el proceso teórico y manual para configurar cada topología.   
A partir de allí, se avanza paso a paso en la automatización de estos procesos, cubriendo áreas como las abstracciones en Python, las pruebas unitarias y de integración, la arquitectura de los archivos de configuración, los scripts en Bash que gestionan todo el proceso y la capa de monitoreo.   
Cada sección incluye explicaciones sobre el desarrollo, la toma de decisiones en el diseño y imágenes que ilustran la implementación.

El objetivo es mostrar cómo se van ensamblando todas las piezas para alcanzar el objetivo final, proporcionando no solo una visión técnica, sino también un contexto que ayude a entender el porqué de cada decisión y cómo estas contribuyen a la construcción de un sistema robusto, escalable y automatizado.

> [!TIP]  
> Puedes darle un vistazo a mi proyecto "Enterprise Data Warehouse: Implementación de Arquitecturas CIF, Kimball & Data Vault 2.0" donde se desarrolla un marco teórico-práctico de las distintas arquitecturas para almacenes de datos y el uso de distintos modelos de datos aplicables a los mismos.
> Luego de la parte teórica se aplica una parte práctica en la cual se desarrollan las distintas arquitecturas y modelos de datos necesarios.
> En cada modelado y arquitectura se hablará de casos de usos, configuraciones, patrones y anti patrones, estrategias de gestión de cambios, gestión de metadatos, entre otros datos de interés.    

## **Replicación**

La replicación de bases de datos es el proceso de duplicar datos de una base de datos a otra (o varias) para garantizar la disponibilidad, la resiliencia y la escalabilidad del sistema.    
A través de la replicación, los cambios realizados en los datos de una base de datos (llamada "origen" o "maestro") se propagan a otras bases de datos (llamadas "réplicas" o "esclavos").    
Este conjunto de bases de datos se llaman bases de datos distribuidas.

Este proceso permite que estas bases se mantengan sincronizadas, asegurando que los usuarios y aplicaciones puedan acceder a datos consistentes, incluso si una de las bases de datos experimenta fallos.
La replicación facilita la recuperación de datos en situaciones de desastre.   
Si un nodo se cae, otro nodo con datos replicados puede tomar su lugar de forma rápida, minimizando el tiempo de inactividad.

Como todo, la búsqueda de estos objetivos traen consigo un conjunto de beneficios y desafíos.  
Por un lado, obtenemos un sistema robusto, con mejora en rendimiento de lectura y escritura y que otorga alta disponibilidad.  
Por el otro, tendremos ciertas complejidades, por ejemplo, según cómo fluya los datos a replicar puede haber problemas a la hora de escribir los datos ya que estos pueden haber sido modificados en el momento de escribirse generando lo que se llama conflictos de escritura.   
Según la cantidad de nodos y la ubicación de los mismos, sumado al nivel determinado de replicación se puede obtener datos que no están en su última versión, dándonos una consistencia eventual.   
Por último, a más nodos, más recursos económicos, de gestión, de hardware, etc.   

Es una herramienta esencial que permite a las organizaciones mantener aplicaciones de alto rendimiento y confiabilidad.   
Sin embargo, requiere una planificación cuidadosa y un manejo adecuado de las posibles inconsistencias y conflictos.

## **Componentes Claves**

- **Nodos**  
  Son las instancias de bases de datos involucradas en el proceso de replicación. Como se mencionó al inicio existen nodos principales (maestros) y nodos secundarios (esclavos o réplicas).

- **Logs de transacciones**  
  En muchos sistemas de replicación, los cambios en los datos se registran en logs de transacciones (en MySQL se llaman binlogs).    
  Estos logs se utilizan para transferir las actualizaciones a las réplicas.

- **Hilos de replicación**  
  Son los procesos que se encargan de leer los logs de transacciones en el nodo principal y aplicar esos cambios en las réplicas.

- **Proceso de sincronización**  
  Es el mecanismo que garantiza que los datos entre los nodos se mantengan consistentes.   
  Dependiendo de la configuración, la sincronización puede ser sincrónica (con confirmación de las réplicas) o asincrónica.

<!-- <p align="center">   <img src="./images/flujo_replicacion.jpg"  width="auto" height="auto"> </p> -->
<p align="center">   <img src="https://i.ibb.co/9mMX6qM4/flujo-replicacion.jpg"  width="auto" height="auto"> </p>

[link imagen](https://i.ibb.co/9mMX6qM4/flujo-replicacion.jpg)

## **Fundamentos De La Replicación De Bases De Datos**
Si bien el objetivo consiste en copiar y mantener datos en múltiples ubicaciones (nodos) para mejorar el rendimiento, la disponibilidad, la tolerancia a fallos y la escalabilidad del sistema, no existe un enfoque único para la replicación ya que depende de los requisitos específicos del proyecto (es decir, los casos de usos del mismo).   

Para estructurar esta idea hay que señalar una serie de categorías (o propiedades) clave que cubren los aspectos más importantes de la replicación.    
Estas categorías nos ayudarán a definir cómo se replicarán los datos, qué topología utilizaremos, cómo manejaremos la consistencia, entre otros aspectos críticos.

Inicialmente voy a nombrarlos y luego voy a desarrollar una explicación para las categoria más importante o que merecen una explicación más desarrollada para el proyecto.   
Es importante entender que muchas de las categorías/características/propiedades mencionadas son universales al mundo de la replicación pero no necesariamente pueda ser utilizado o realizado en MySQL.

- **Topologías**:    
  Las topologías se refieren a la forma en que los nodos de una base de datos están conectados y cómo se distribuyen los datos entre ellos.   
  Las principales topologías son:
  - **Maestro-Esclavo** (Master-Slave): Un nodo maestro maneja escrituras y los esclavos replican datos para lecturas.    
  - **Maestro-Maestro** (Master-Master): Todos los nodos pueden leer y escribir, replicando cambios entre sí.   
  - **En Cadena/Anillo/Circular** (Chain Replication): Los datos se replican en secuencia de un nodo al siguiente.  
  - **Jerárquica** (Hierarchical Replication): Los nodos se organizan en una estructura de árbol, replicando datos desde un nodo raíz.
  - **Punto a Punto** (Peer-to-Peer): Todos los nodos son iguales y replican datos entre sí sin un nodo central.  
  - **Mecanismos Avanzados De Replicación**:   
    "Combinación" del tipo Maestro-Esclavo y Maestro-Maestro pero con un mecanismo de consenso para garantizar coherencia y alta disponibilidad.   
    Por ejemplo: Replicación en Grupo (MySQL).    
    Realmente no es una topología (pura, más bien un "híbrido") pero es importante que se nombre.

- **Nivel de sincronización**: El nivel de sincronización se refiere a cuándo y cómo se propagan los cambios entre los nodos. Estos pueden ser:
  - **Asíncrona** (Async):  Los cambios se replican después de confirmarse en el nodo principal, permitiendo retrasos.
  - **Síncrona** (Sync): Los cambios se replican en todos los nodos antes de confirmarse, garantizando consistencia fuerte.
  - **Semi-síncrona** (Semi-Sync): Los cambios se replican en al menos un nodo secundario antes de confirmarse, equilibrando consistencia y rendimiento. 

- **Método de replicación**: El método de replicación se refiere a cómo se copian los datos entre los nodos. Las principales técnicas son:
  - **Basada en registros de transacciones** (Log-Based Replication): Se replican los registros de transacciones (logs) del nodo principal.
  - **Basada en GTID** (Global Transaction Identifiers): Se usan identificadores únicos globales para rastrear y replicar transacciones. 
  - **Basada en declaraciones** (Statement-Based Replication): Se replican las sentencias SQL ejecutadas en el nodo principal.
  - **Basada en filas** (Row-Based Replication): Se replican los cambios en filas específicas de las tablas.
  - **Basada en desencadenadores** (Trigger-Based Replication): Se usan triggers para capturar y replicar cambios en las tablas.
  - **A través de la Captura de datos** (CDC - Change Data Capture): Se capturan y replican solo los cambios en los datos, no todo el conjunto.
  
- **Consistencia**: La consistencia se refiere a cómo se garantiza que todos los nodos tengan los mismos datos en un momento dado.
  - **Consistencia Fuerte** (Strong Consistency): Todos los nodos ven los mismos datos al mismo tiempo.
  - **Consistencia Eventual** (Eventual Consistency): Los nodos eventualmente convergen si no hay nuevas escrituras.
  - **Consistencia Causal** (Causal Consistency): Las operaciones relacionadas causalmente se ven en el orden correcto.
  - **Consistencia de Lectura-Escritura** (Read-Your-Writes Consistency): Un usuario siempre ve sus propias escrituras.
  - **Consistencia Linealizable** (Linearizability): Todas las operaciones parecen ocurrir en un orden único y global.  
  - **Consistencia FIFO**: Las escrituras de un mismo usuario se ven en el orden en que se realizaron.
  - **Consistencia Secuencial**: Todas las operaciones parecen ocurrir en un orden único, pero no necesariamente real. 

- **Alcance**: El alcance define qué parte de la base de datos se replica. Las categorías incluyen:
  - **Replicación Completa**: Se replica toda la base de datos en todos los nodos.  
  - **Replicación Parcial**: Solo se replican ciertas tablas, filas o columnas.
  - **Replicación de Solo Lectura**: Los nodos secundarios solo permiten consultas de lectura.  

- **Direccionalidad**: La direccionalidad se refiere a cómo fluyen los datos entre los nodos en un sistema de replicación. Estas pueden ser:
  - **Unidireccional** (One-Way Replication): Los datos fluyen en una sola dirección, de un nodo maestro a uno o más esclavos.
  - **Bidireccional** (Two-Way Replication):  Los datos fluyen en ambas direcciones entre dos nodos. 
  - **Multidireccional** (Multi-Way Replication): Los datos fluyen entre múltiples nodos en una red compleja. 

- **Frecuencia**: 
  - **En tiempo real**: Los cambios se replican inmediatamente después de ocurrir.
  - **Periódica**: Los cambios se replican en intervalos regulares (por ejemplo, cada 5 minutos). 
  - **Bajo demanda**: Los cambios se replican solo cuando se solicitan manualmente.   

- **Tolerancia a fallos y recuperación**: 
  - **Replicación con conmutación automática por fallo** (Failover): Si el nodo principal falla, un nodo secundario toma su lugar automáticamente.  
  - **Replicación con recuperación punto en el tiempo** (Point-in-Time Recovery): Permite recuperar datos hasta un momento específico antes de un fallo.  
  - **Replicación con detección y resolución de conflictos**: Incluye mecanismos para detectar y resolver conflictos cuando los mismos datos se modifican en múltiples nodos.  

### **Topologías**

#### **Replicación Maestro-Esclavo (Master-Slave)**
En este modelo un nodo actúa como el maestro (o principal), mientras que uno o más nodos secundarios actúan como esclavos (o réplicas).   
Los esclavos reciben las actualizaciones del maestro y las aplican, pero no pueden realizar modificaciones en los datos por sí mismos, por ende solo se encargan de las lectura y replican las escrituras del maestro.    
Es el modelo mas simple y común en sistemas de bases de datos.
Dado su simplicidad puede utilizarse en bases de datos relacionales y noSQL.   

Queremos utilizar esta estrategía cuando queremos tener alta disponibilidad y escalabilidad de lectura, generado una reducción de carga en el servidor principal.   
También cuando queremos tener copia de seguridad de los datos para realizar una recuperación.   
Recuerde que tendrá escrituras limitadas (un solo nodo puede escribir, el maestro), y dependiendo de su necesidad de consistencia de datos pueda tener datos con consistencia eventual.  

<!-- <p align="center">   <img src="./images/mysql-replicacion-maestro-esclavo.jpg"  width="auto" height="auto"> </p> -->
<p align="center">   <img src="https://i.ibb.co/ccQMpvB6/mysql-replicacion-maestro-esclavo.jpg"  width="auto" height="auto"> </p>
<p align="center"><em>Un maestro que replica en un único esclavo</em></p>

[link imagen](https://i.ibb.co/ccQMpvB6/mysql-replicacion-maestro-esclavo.jpg)
  
#### **Replicación Maestro-Maestro (Master-Master)** 
En este modelo dos o más nodos actúan como maestros, es decir, cada nodo puede aceptar escrituras y replicarlas a los demás nodos.     
Cada nodo en el clúster es tanto maestro como esclavo al mismo tiempo, permitiendo que cada nodo tenga su propio conjunto de datos.   
Puede realizarse en base de datos relacionales como NoSQL.     

En general se utiliza esta topología cuando se quiere tener aplicaciones que operan en múltiples ubicaciones geográficas mejorando el rendimiento y la disponibilidad local.    
También se utiliza cuando se tiene un volumen de escritura alto y se debe distribuir la carga entre nodos.    
Este modelo tiene más complejidad que el anterior ya que hay mas conflictos de escritura, latencia y propagación de cambios llevando a problemas de consistencia.   
Nótese que cuando varios nodos escriben pueden producirse conflictos de datos si los mismos datos se modifican simultáneamente en diferentes nodos.   

> [!TIP]    
> En estos casos es necesario implementar mecanismos de resolución de conflictos, como el uso de timestamps o versiones de datos.      
> Incluso si se tiene una Primary Key con auto incremento hay que tener cuidado desde que nodo se inserta los datos.   

<!-- <p align="center">   <img src="./images/multi-master-replication-postgresql.png"  width="auto" height="auto"> </p> -->
<p align="center">   <img src="https://i.ibb.co/TDLYdcVx/multi-master-replication-postgresql.png"  width="auto" height="auto"> </p>

[link imagen](https://i.ibb.co/TDLYdcVx/multi-master-replication-postgresql.png)


#### **Replicación Circular**  
La replicación circular es una variación de la replicación maestro-maestro en la que los nodos están organizados en un círculo, donde cada nodo replica sus datos al siguiente nodo en la secuencia.     
Al llegar al último nodo, este replica sus datos al primer nodo, cerrando el círculo.  

En general se utiliza esta topología cuando se quiere tener sistemas con múltiples nodos de escritura donde no hay un nodo maestro claramente definido y se necesita una distribución equitativa de las cargas de trabajo de escritura.    
Al replicar en forma de círculo, cada nodo depende de los demás y si un nodo cae, los demás nodos pueden seguir funcionando sin interrupciones.     
Se sigue teniendo conflictos de escritura y latencia pero, sobre todo, se aumenta la complejidad ya que la recuperación puede ser más compleja debido a la estructura circular. 

<!-- <p align="center"> <img src="./images/mysql-circular-replication.png"  width="auto" height="400"> </p> -->
<p align="center"> <img src="https://i.ibb.co/6R3KWBwv/mysql-circular-replication.png"  width="auto" height="400"> </p>

[link imagen](https://i.ibb.co/6R3KWBwv/mysql-circular-replication.png)

#### **Replicación de Grupo (Group Replication)**   
La replicación de grupo es un modelo avanzado de replicación (y no una topología como tal) donde varios nodos trabajan en conjunto como un solo grupo y los datos se replican entre todos los miembros del grupo.    
En lugar de depender de un nodo principal o un nodo líder, todos los nodos tienen un rol similar.  

En este modelo, cada nodo actúa como parte de un conjunto de nodos replicados.    
No hay una distinción clara entre maestro y esclavo ya que todos los nodos en el grupo tienen los mismos privilegios (aunque esto es según la configuración).     
Los cambios realizados en cualquier nodo del grupo deben ser propagados y aceptados por el resto de nodos a través de un protocolo de consenso (como Paxos o Raft).  

De esta forma las escrituras realizadas en un nodo deben ser propagadas a los otros nodos en el grupo y deben ser completadas por la mayoría de nodos para garantizar que los datos estén consistentes.     
Esto puede implicar una pequeña latencia en la propagación de los cambios a los demás nodos.     
También cualquier nodo en el grupo puede servir para realizar lecturas ya que todos tienen la misma versión de los datos.   

En caso de que un nodo se caiga, el grupo sigue funcionando porque los demás nodos tienen copias completas de los datos.     
El sistema puede elegir un nuevo líder si es necesario, pero esto no implica que haya un nodo maestro de forma permanente.    
La transición de liderazgo es gestionada por el algoritmo de consenso.

En este modelo los nodos "maestros" son llamados primarios y los nodos "esclavos" son llamados secundarios.

> [!NOTE]  
> El protocolo de consenso es un conjunto de reglas y mecanismos que permiten que varios nodos o partes distribuidas de un sistema lleguen a un acuerdo común sobre una serie de decisiones o valores, incluso cuando algunos nodos pueden fallar o comportarse de manera incorrecta.    
> En sistemas distribuidos, donde no hay un único punto de control, es fundamental que todos los nodos estén sincronizados para evitar inconsistencias.
>
> - **Paxos**:    
>  Garantiza que todos los nodos lleguen a un acuerdo sobre un valor (a través de varias fases), incluso si algunos nodos fallan.    
>  Ningún nodo es líder. Es robusto y altamente tolerante a fallos, pero su complejidad de implementación lo hace difícil de entender y manejar.
>
> - **Raft**:    
>  Garantiza la consistencia en sistemas distribuidos, pero con un enfoque en un líder único que gestiona las operaciones de escritura y replica los cambios a los demás nodos.   
>  Es más fácil de implementar y entender que Paxos y es ampliamente utilizado en bases de datos distribuidas.   
> Apache Kafka (desde la versión 2.8.0) utiliza un sistema propio de consenso basado en raft que se denomina KRaft (Kafka Raft).   
> Anteriormente utilizaba el servicio Zookeeper para gestionar la coordinación y consenso entre los nodos del clúster.    
> Zookeeper utiliza un algoritmo llamado ZAB (Zookeeper Atomic Broadcast) que es similar al concepto de consenso utilizado por Paxos y Raft.     


Tipos de grupo de replicación:
- **Single-Primary**:  
  En este modo, solo un nodo (el primario) puede manejar operaciones de escritura.   
  Los demás nodos (los secundarios) son de solo lectura.   
  En caso de fallo del nodo primario se elige uno nuevo.    
  Este modo se utiliza cuando se tiene sistemas con más lecturas que escrituras, se necesita coherencia fuerte y un enfoque más sencillo sin la complejidad de manejar conflictos de escritura

- **Multi-Primary**:  
  En este modo, todos los nodos pueden manejar operaciones de escritura.   
  Los cambios se replican entre todos los nodos y el grupo garantiza que las transacciones se apliquen en el mismo orden en todos los nodos.   
  Nuevamente si un nodo falla, los demás siguen funcionando sin interrupciones.    
  Este modo se utiliza cuando se tiene un sistema con muchas escrituras, cuando se tiene nodos en diferentes regiones y necesitas que cada uno pueda manejar escrituras localmente sumado a la necesidad de disponibilidad es un factor crítico.   

Ahora creo que una pregunta válida es ¿por qué no es una topología como tal?   
Esto se desprende de la definición que define que una topología se refiere a la estructura física o lógica de cómo los nodos de una base de datos están conectados y cómo fluyen los datos entre ellos.     
Esto significa que se enfoca en la conectividad y el flujo de datos entre nodos, pero no define cómo se garantiza la coherencia o cómo se manejan los fallos.    
Entonces, este modelo no es una topología pura porque no define una estructura específica de conexión entre nodos (como lo hacen las topologías mencionadas antes).    
En lugar de eso, es un mecanismo de replicación avanzado que se puede aplicar sobre diferentes topologías ya que no define:
- **Una estructura fija**: Como anillo, árbol, punto a punto, etc.
- **Tiene distintos modos**: Multi-Primary o Single-Primary.
- **Se enfoca en el consenso y la coherencia**:    
  Utiliza paxos para garantizar que todos los nodos estén de acuerdo con el orden de las transacciones.    
  Esto es un mecanismo de replicación, no una topología.

Aun así dados los casos de usos (según el tipo) hay que tener en cuenta la replicación de grupo puede ser compleja de configurar y administrar, especialmente cuando se trata de conflictos y fallos de nodos y dado que se utilizan algoritmos como Paxos o Raft para garantizar la consistencia y la resolución de fallos, esto puede tener un impacto en el rendimiento debido a la necesidad de alcanzar consenso entre los nodos.

### **Direccionalidad**

- **Unidireccional**:     
  Este tipo de replicación se da cuando los datos solo se propagan en una dirección, es decir, de un nodo principal a uno o más nodos secundarios.    
  Este modelo es común en escenarios donde se necesita escalar la lectura, como en aplicaciones de alta disponibilidad donde las consultas se distribuyen entre los nodos secundarios.
  
- **Bidireccional**:    
  En este caso, los datos pueden propagarse en ambas direcciones, entre dos nodos.   
  Este modelo es utilizado cuando se requiere que ambos nodos puedan ser puntos de escritura, como en una configuración maestro-maestro, donde ambos nodos actúan como maestros.   
  Esto es más complejo debido a la posibilidad de conflictos de escritura, que deben ser gestionados adecuadamente.

- **Multidireccional**:     
  Es como el modo bidireccional pero en vez de enviar a dos direcciones los datos fluyen entre múltiples nodos en una red compleja, donde cada nodo puede enviar y recibir datos de varios nodos.   
  Es decir, si se tiene 4 nodos (A, B, C y D) cuando existe alguna nueva inserción, cambio, etc, el nodo A replica en B, C y D (y no en B como el bidireccional).   

> [!NOTE]   
> Este caso no es soportado en MySQL ya que al configurar el parámetro de replicación solo se acepta un único maestro.

### **Nivel de sincronización**
- **Nivel Sincrónico**:      
  En este nivel, una transacción en el nodo principal (o maestro) no se considera completada hasta que todos los nodos secundarios (esclavos) han recibido y confirmado la actualización.    
  Este enfoque asegura una consistencia fuerte de los datos, pero puede introducir latencia debido a la espera de los nodos secundarios.   

- **Nivel Asincrónico**:      
  En este nivel, el nodo principal no espera la confirmación de los nodos secundarios para completar una transacción.   
  Esto puede mejorar el rendimiento, pero introduce el riesgo de una consistencia eventual ya que los datos pueden no estar completamente sincronizados en tiempo real entre todos los nodos.

- **Nivel Semi-Síncrono**:      
  En este nivel, el maestro espera a que al menos un esclavo confirme la recepción de los cambios antes de continuar.    
  De esta forma se proporciona un equilibrio entre consistencia y rendimiento.

> [!IMPORTANT]  
> MySQL admite por defecto el nivel asincrónico y el nivel semi-sincrónico.   
> El nivel sincrónico no es admitido, en el proyecto se intenta simular usando las propiedades de semi-sync para que espere que todos los nodos confirmen que recibieron la nueva información.    
> La solución no es funcional, para resolver esto hay que utilizar MySQL Galera ó la solución de Percona (o desarrollar un plugin personalizado).   

## **Método De Replicación**
- **Replicación Basada en Registros de Transacciones (Binlog)**:  
  Los BinLogs (Binary Logs o registros binarios) son archivos que contienen un registro de todas las modificaciones realizadas en la base de datos.   
  Estos logs son esenciales para varias tareas como la replicación de bases de datos, la recuperación ante desastres y la auditoría de cambios. 

  Se pueden clasificar en:
  - **Statement-Based**: Registra las sentencias SQL ejecutadas (por ejemplo, INSERT, UPDATE, DELETE).
  - **Row-Based**: Registra los cambios en las filas afectadas (por ejemplo, los valores antes y después de una actualización).
  - **Mixed**: Combina ambos formatos, utilizando Statement-Based para la mayoría de las consultas y Row-Based para casos específicos.

- **Replicación Basado en GTID** (Global Transaction Identifiers):   
  GTID es una característica de MySQL que asigna un identificador único global a cada transacción.    
  Esto simplifica la replicación y la gestión de clústeres ya que permite identificar y rastrear transacciones de manera única en todos los servidores.    
  Aunque el término GTID es específico de MySQL (y MariaDB), el concepto de identificar transacciones de manera única es común en muchos sistemas de bases de datos. 

## **Consistencias para sistemas distribuidos**
La consistencia en la replicación de bases de datos es un concepto crítico que define el comportamiento de los datos en sistemas distribuidos cuando se realizan operaciones de lectura y escritura.   
La consistencia determina cuán rápido los cambios en una réplica se propagan a otras réplicas y cómo se manejan las lecturas en presencia de escrituras concurrentes.

1. **Consistencia Fuerte (Strong Consistency)**      
  Garantiza que, después de que se realiza una escritura en el sistema, todas las lecturas posteriores (en cualquier nodo) reflejarán esa escritura.   
  En otras palabras, los datos siempre estarán actualizados y todas las réplicas son coherentes en todo momento.   
  Es la consistencia que se encontrará en los sistemas transaccionales.   
  La desventaja de este tipo de consistencia es que introduce alta latencia ya que las escrituras deben ser propagadas y confirmadas por todas las réplicas antes de que se pueda confirmar la operación de escritura.

2. **Consistencia Eventual (Eventual Consistency)**   
  La consistencia eventual significa que, dado un tiempo suficiente sin nuevas escrituras, todas las réplicas de los datos eventualmente se sincronizan y serán coherentes entre sí.   
  Sin embargo, entre el momento de una escritura y su propagación a todas las réplicas, las lecturas pueden devolver datos inconsistentes.   
  No hay garantía de que las lecturas reflejen siempre la escritura más reciente, pero el sistema asegura que, eventualmente, todas las réplicas tendrán el mismo valor después de un período de tiempo.   
  De esta forma se mejora el rendimiento y la disponibilidad ya que no se requieren confirmaciones sincrónicas de todas las réplicas antes de confirmar una escritura.   
  Esto permite a los sistemas manejar una gran carga de trabajo con baja latencia pero puede generar lecturas inconsistentes temporalmente, lo que puede ser inapropiado para aplicaciones que requieren datos completamente coherentes en todo momento.
  Es el sistema que generalmente se encuentra en las bases de datos NoSQL ó cualquier que cumpla con las características **AP** (o **DT** en español) del teorema CAP (Consistencia-**D**isponibilidad-**T**olerancia a Particiones).

3. **Consistencia Causal (Causal Consistency)**   
  Asegura que las operaciones de escritura que están causalmente relacionadas se vean en el mismo orden en todas las réplicas.   
  Es decir, si una operación de escritura depende de una operación anterior (por ejemplo, una actualización que sigue a una lectura), entonces todas las réplicas deben ver esas operaciones en el mismo orden.   
  Por ejemplo si la operación A causó la operación B (imaginemos que una persona realiza una actualización y otro nodo lee ese valor antes de realizar su propia actualización), los nodos aseguran que las actualizaciones ocurran en el mismo orden en todos los nodos.   
  Esto mejora la coherencia sin incurrir en la sobrecarga de la consistencia fuerte, permitiendo una replicación eficiente mientras mantiene la coherencia de las operaciones que están causalmente relacionadas pero requiere más mecanismos de coordinación y seguimiento de dependencias de las operaciones que la consistencia eventual, pero no llega a ser tan costoso como la consistencia fuerte.

4. **Consistencia de Lectura-Escritura (Read-Your-Writes Consistency)**    
  Garantiza que un cliente verá siempre su propia escritura inmediatamente después de haberla realizado, es decir, después de que un cliente escriba un dato, cualquier lectura posterior del mismo cliente verá esa escritura.  
  Esto significa que el sistema garantiza que las escrituras de un cliente sean visibles para ese cliente en cualquier réplica, pero no necesariamente a otros clientes o nodos.  

5. **Consistencia Linealizable (Linearizability)**   
  Es una forma estricta de consistencia en la que las operaciones en un sistema se procesan de tal manera que parecen ocurrir instantáneamente en algún punto entre su inicio y su finalización.   
  En otras palabras, las operaciones se deben ver en un orden global coherente y en tiempo real.
  Garantiza que cada operación de escritura se complete de manera que todas las lecturas posteriores vean ese cambio de manera consistente, como si las operaciones se realizaran en una secuencia lineal sin superposiciones.   
  Como en la consistencia fuerte esto generalmente genera alta latencia ya que el sistema debe esperar confirmación de todas las réplicas para garantizar el orden estricto de las operaciones.

> [!NOTE]     
> A priori la consistencia linealizable y fuerte pueden parecen ser similares pero se diferencian en los requisitos y garantías que ofrecen respecto al orden y la visibilidad de las operaciones.  
> - La consistencia fuerte SIEMPRE refleja la última escritura confirmada mientras que en la consistencia Linealizable las operaciones TIENEN UN ORDEN GLOBAL COHERENTE y SECUENCIAL.  
> 
> - En la consistencia Fuerte todas las lecturas reflejan los mismos datos mientras que en la linealizable es en ordenes de las operaciones.
>
> - Se utiliza la consistencia Fuerte en sistemas donde se requiere consistencia inmediata y precisa mientras que la consistencia Linealizable se utiliza en sistemas donde el orden global de las operaciones es crucial.   

6. **Consistencia FIFO**      
  Garantiza que las operaciones se apliquen en el orden en que fueron enviadas.   
  Esto significa que si una operación A llega antes que una operación B, la operación A debe ser procesada antes que B en todos los nodos.   
  Si bien esto asegura que todas las réplicas vean las operaciones en el mismo orden, no necesariamente reflejan los cambios de otros usuarios o de otros nodos de inmediato.   
  Da como ventaja que mantiene el orden de las operaciones y puede ser útil en sistemas que requieren que las operaciones se apliquen en secuencia pero puede generar inconsistencias temporales si no se combina con otros modelos de consistencia más estrictos.   

7. **Consistencia Secuencial**  
  Asegura que las operaciones en un sistema se procesan en un orden secuencial, pero no necesariamente en el orden en que ocurrieron en la realidad.     
  Es decir, todas las operaciones deben ser vistas por todos los nodos en un orden consistente, pero no es necesario que este orden coincida con el orden real de las operaciones.   
  Proporciona coherencia sin necesidad de una sincronización estricta de tiempo, lo que mejora la disponibilidad y reduce la latencia, al mismo tiempo no garantiza que las operaciones se vean en el mismo orden en el que fueron realizadas.

## **MySQL**
MySQL es un sistema de gestión de bases de datos relacionales de código abierto.   
Es conocido por su rendimiento, confiabilidad y facilidad de uso y es compatible con una amplia variedad de sistemas operativos.
Como todo gestor relacional utiliza el lenguaje SQL para gestionar y manipular los datos.   
Si bien utiliza SQL no utiliza el estándar ANSI por completo ya que contiene modificaciones propias.

> [!NOTE]    
> Para el proyecto se utiliza la versión 8.4.3.

### **Archivo de configuración y Plugins**
Como veremos en las próximas líneas del proyecto hay ciertas configuraciones que hay que realizar para lograr nuestro objetivo.    
Por un lado debemos configurar el servidor de MySQL con ciertas propiedades y por otro debemos extender su funcionalidad con plugins.  

#### **my.cnf**:  
Es el archivo de configuración principal de MySQL.    
Contiene parámetros y opciones que controlan el comportamiento del servidor MySQL.    
Su ruta en general es /etc/my.cnf (para linux).  
Algunos de los aspectos que se pueden configurar en my.cnf incluyen aspectos de:
- **Replicación**: Permite definir el tipo de método de replicación, topología y/ó nivel de sincronización.
- **Memoria**: Permite definir el tamaño del buffer de consultas o el tamaño de la memoria asignada para operaciones de ordenación.
- **Red**: Permite definir el puerto en el que escucha el servidor MySQL.
- **Almacenamiento**: Permite definir la ubicación de los archivos de datos y logs.
- **Seguridad**: Permite definir la configuración de usuarios y permisos.

> [!TIP]      
> La interacción con my.cnf permite personalizar y optimizar el servidor MySQL para adaptarlo a las necesidades específicas, para nuestro caso será la replicación.   
>  Para nuestro caso se realizará de forma automatizada a través del script ./ejecutar_proyecto.sh.    

#### **Plugins**:  
Los plugins de MySQL son módulos que extienden la funcionalidad del servidor MySQL.    
Los mismos pueden añadir nuevas características, como:
- **Replicación**: Como la replicación en grupo, o el nivel de sincronización semi-sync.
- **Autenticación**: Plugins para autenticar usuarios mediante métodos no nativos (por ejemplo, autenticación mediante PAM o LDAP).
- **Almacenamiento**: Plugins para añadir nuevos motores de almacenamiento (por ejemplo, InnoDB, MyISAM, etc.).
- **Funciones**: Plugins para añadir nuevas funciones SQL.
- **Auditoría**: Plugins para registrar y auditar eventos en la base de datos.

La instalación de estos, generalmente, sigue estos pasos:
1. **Descargar el Plugin**:  
  Se debe obtener el plugin que sea compatible con la versión de MySQL utilizada.    
  Los plugins pueden ser proporcionados por MySQL o por terceros.

> [!TIP]    
> Algunos plugins vienen incluido en MySQL pero no están habilitados de forma predeterminada.  

2. **Copiar el Plugin al Directorio de Plugins**:    
  Se copia el plugin  y se almacena en la carpeta específica para los plugins en MySQL.   
  El mismo tiene una extensión específica para el sistema operativo utilizado, por ejemplo .dll si es Windows o .so si es linux.   
  Las posibles carpetas son: /usr/lib/mysql/plugin/ (linux) o $DIR_MYSQL/lib/plugin (Windows).

3. **Instalar el Plugin**:   
  A través de un usuario con privilegios administrativos debe instalarse el plugin con la query:     
    ``` sql
      INSTALL PLUGIN nombre_del_plugin SONAME 'nombre_archivo_compartido.[so|dll]';
    ``` 
  
> [!TIP]      
> Hay casos donde no hace falta realizar esta query y solo definir el plugin en my.cnf.   

4. **Verificar instalación exitosa**:    
  Se realiza una query con: 
    ``` sql
      SHOW PLUGINS; -- Muestra todos los plugins instalados.
    ``` 

En el proyecto se utilizará los plugins para: 
  - **Replicación en grupo**: "group_replication.so".
  - **Sincronización semi-sync**: "semisync_source.so"

### **Bin-Log**
En MySQL los BinLogs permiten registrar todas las operaciones de modificación, como INSERT, UPDATE, DELETE, entre otras y mantienen un seguimiento de todas las transacciones para poder recuperarlas o replicarlas en otro servidor.   

#### **Tipos de BinLogs en MySQL**  
Los tipos de BinLog se refieren a los eventos que se registran.  
Hay tres tipos:

1. **BinLog de eventos de consulta**:    
  Los eventos de consulta son los que registran las consultas que modifican el estado de la base de datos (INSERT, UPDATE, DELETE).
2. **BinLog de eventos de transacciones**:    
  Si MySQL está configurado para usar transacciones (InnoDB o NDB), los BinLogs pueden registrar eventos de transacciones completas, asegurando que las transacciones se reproduzcan de forma coherente en un sistema esclavo.
3. **BinLog de eventos de fila (Row-based logging)**:     
  Este tipo de log registra las modificaciones realizadas en los valores de las filas proporcionando un control más granular.     
  A diferencia del registro de consultas, que registra las consultas completas, el registro de fila graba la modificación exacta de los datos a nivel de fila.

#### **Formatos de BinLogs**  
Los formatos de BinLog determinan cómo se registran esos eventos en los archivos de log.

1. **Statement-based logging** (SBL):    
  Registra las sentencias SQL que modifican la base de datos (por ejemplo, un INSERT, UPDATE o DELETE).    
  Este formato es eficiente pero tiene algunas limitaciones en cuanto a la replicación de ciertas operaciones, como funciones no deterministas.
  Lo bueno es que los archivos binarios son más pequeños al solo registrar las consultas ahorrando espacio y siendo eficiente en la replicación para consultas simples.     
  Puede haber problemas con la consistencia de los datos si el estado de los datos varía entre el maestro y el esclavo durante la ejecución de la consulta.

2. **Row-based logging** (RBL):    
  Registra la modificación exacta a nivel de fila, lo que es más preciso y confiable para replicar cambios en situaciones donde la consulta es compleja.    
  Este enfoque puede generar un mayor volumen de logs generando más trabajo de procesamiento ya que MySQL debe hacer un seguimiento detallado de las filas afectadas.    
  Por otro lado, da una mayor precisión en la replicación ya que se registran los cambios exactos en los datos.     
  Además, a diferencia de SBL no depende del estado de la base de datos ni de funciones no deterministas, lo que evita problemas de inconsistencia.     

3. **Mixed-based logging** (MBL):   
  Es una combinación de los dos anteriores.    
  MySQL decide automáticamente cuándo usar el registro basado en sentencias o en filas, dependiendo de la operación y de la situación.
  Su desventaja esta en que puede ser un poco más difícil de controlar ya que depende de las decisiones internas de MySQL sobre cuál formato usar.   

> [!IMPORTANT]    
> Cuando se utiliza bin-log para replicar debe proveerse la ubicación del mismo y la posición en donde debe empezar a replicar en cada nodo.    
> Veremos esto en la topología maestro-esclavo a través del uso de Bin-Log y como podemos "automatizarlo".

#### **Arquitectura Del Bin-Log**  
El bin-log contiene los siguientes componentes necesarios:
- **Binlog Files**: Archivos físicos en el disco que almacenan los eventos.
- **Binlog Index**: Un archivo que contiene la lista de todos los archivos de binlog.
- **Binlog Cache**: Una memoria intermedia en RAM que almacena eventos antes de escribirlos en el archivo de binlog.
- **Binlog Format**: Define cómo se registran los eventos (Statement-Based, Row-Based o Mixed).

#### **Flujo Del Bin-Log**
``` 
  Un cambio ocurre en la base de datos (por ejemplo, una inserción) -->  
  El evento se registra en el binlog cache -->  
  El evento se escribe en el archivo de binlog en el disco -->  
  En replicación, los esclavos leen el binlog del maestro y aplican los cambios.
``` 

#### **Consultar Bin-Log**
Para consultar el estado del Bin-Log podemos realizarlo de varias maneras, desde la línea de comando, herramienta de consultas como Workbench o plataformas de bases de datos (por ejemplo Adminer).   

Podemos realizar las siguientes acciones de interés:   
- Listar los archivos de binlog disponibles en el servidor: SHOW BINARY LOGS;  
  ``` sql
  SHOW BINARY LOGS;  -- Obtendremos una salida como la siguiente
      +---------------+-----------+-----------+
      | Log_name      | File_size | Encrypted |
      +---------------+-----------+-----------+
      | binlog.000001 |   2973491 | No        |
      | binlog.000002 |      4098 | No        |
      | binlog.000003 |       557 | No        |
      | binlog.000004 |       158 | No        |
      +---------------+-----------+-----------+
  ``` 

> [!TIP]    
> El nombre del bin-log debe definirse en my.cnf.   
> En mi caso utilice el nombre "binlog".

- Ver eventos de binlog en tiempo real: 
  ``` sql
    SHOW BINLOG EVENTS;  -- Obtendremos una salida como la siguiente

      +---------------+-----+----------------+-----------+-------------+-------------------------------------------------------------------+
      | Log_name      | Pos | Event_type     | Server_id | End_log_pos | Info                                                              |
      +---------------+-----+----------------+-----------+-------------+-------------------------------------------------------------------+
      | binlog.000001 |   4 | Format_desc    |         1 |         127 | Server ver: 8.4.3, Binlog ver: 4                                  |
      | binlog.000001 | 127 | Previous_gtids |         1 |         158 |                                                                   |
      | binlog.000001 | 158 | Anonymous_Gtid |         1 |         235 | SET @@SESSION.GTID_NEXT= 'ANONYMOUS'                              |
      | binlog.000001 | 235 | Query          |         1 |         339 | use `mysql`; TRUNCATE TABLE time_zone                             |
      | binlog.000001 | 339 | Anonymous_Gtid |         1 |         416 | SET @@SESSION.GTID_NEXT= 'ANONYMOUS'                              |
      | binlog.000001 | 416 | Query          |         1 |         525 | use `mysql`; TRUNCATE TABLE time_zone_name                        |
      | binlog.000001 | 525 | Anonymous_Gtid |         1 |         602 | SET @@SESSION.GTID_NEXT= 'ANONYMOUS'                              |
      | binlog.000001 | 602 | Query          |         1 |         717 | use `mysql`; TRUNCATE TABLE time_zone_transition                  |
      | binlog.000001 | 717 | Anonymous_Gtid |         1 |         794 | SET @@SESSION.GTID_NEXT= 'ANONYMOUS'                              |
      | binlog.000001 | 794 | Query          |         1 |         914 | use `mysql`; TRUNCATE TABLE time_zone_transition_type             |
  ``` 

> [!TIP]    
> Si deseas ver menos datos utilice la siguiente query:    
> SHOW BINLOG EVENTS IN 'binlog.000001' FROM 1 LIMIT 10;    
> Puede cambiar los valores según su necesidad.   

-  Ver información sobre el estado de los archivos de log-bin en el servidor de origen (requiere el privilegio REPLICATION CLIENT):   
  ``` sql
    SHOW BINARY LOG STATUS -- Obtendremos una salida como la siguiente
    +---------------+----------+-------------------------+------------------+-------------------+
    | File          | Position | Binlog_Do_DB            | Binlog_Ignore_DB | Executed_Gtid_Set |
    +---------------+----------+-------------------------+------------------+-------------------+
    | binlog.000002 |     2067 | proyecto_matias_alvarez |                  |                   |
    +---------------+----------+-------------------------+------------------+-------------------+
  ``` 

Notará que al momento de configurar la replicación a través de Bin-Log deberemos utilizar algunos de estas queries.    

### **GTID**
Es un mecanismo avanzado de replicación en MySQL que asigna un identificador único global a cada transacción en una base de datos.    
Este identificador permite rastrear y gestionar las transacciones de manera más eficiente en entornos de replicación.    
Dada esta naturaleza no hace falta hacer referencia a archivos de registro o a sus posiciones (a diferencia de bin-logs).   

> [!NOTE]   
> Esto genera menos configuraciones y facilita más la realización de replicación con alguna topología.

Cada transacción recibe un GTID en el formato source_id:transaction_id, donde:  
- **source_id**: Identifica el servidor donde se originó la transacción en formato UUIDD.  
- **transaction_id**: Es un contador secuencial que identifica la transacción dentro de ese servidor.  

Por ejemplo: 
```
  3E11FA47-71CA-11E1-9E33-C80AA9429562:23
```
El id de la fuente es: 3E11FA47-71CA-11E1-9E33-C80AA9429562
y el id de la transacción es el 23.

> [!TIP]  
> MySQL 8.4 también admite GTID etiquetados.   
> Un GTID etiquetado consta de tres partes, separadas por dos puntos:     
> source_id:tag:transaction_id    
> Donde tag es una cadena definida por el usuario que se utiliza para identificar un grupo específico de transacciones.  
>  Por ejemplo: ed102faf-eb00-11eb-8f20-0c5415bfaa1d:Realizado_en_host4:117

Los GTID siempre se conservan entre la fuente y la réplica.    
Esto significa que siempre se puede determinar la fuente de cualquier transacción aplicada en cualquier réplica examinando su registro binario.    
Además, una vez que se confirma una transacción con un GTID determinado en un servidor determinado, ese servidor ignora cualquier transacción posterior que tenga el mismo GTID.    
Por lo tanto, una transacción confirmada en la fuente no se puede aplicar más de una vez en la réplica lo que ayuda a garantizar la coherencia.

#### **Arquitectura De GTID**  
Los componentes necesarios son los siguientes:    
- **GTID Set**: Un conjunto de GTIDs que representan las transacciones aplicadas en un servidor.
- **GTID Executed**: El conjunto de GTIDs que se han ejecutado en el servidor.
- **GTID Purged**: El conjunto de GTIDs que se han purgado (eliminado) del binlog.
- **GTID Mode**: El modo en el que opera el servidor (puede ser ON, OFF o OFF_PERMISSIVE).  
  - **ON**: El servidor utiliza GTID para todas las transacciones.   
  - **OFF**: El servidor no utiliza GTID.   
  - **OFF_PERMISSIVE**: El servidor puede trabajar con transacciones que tienen o no GTID.

#### **Flujo De GTID**   
```
  Ocurre una transacción en el servidor maestro -->  
  Se asigna un GTID único a la transacción -->  
  La transacción se registra en el binlog con su GTID -->  
  Los esclavos leen el binlog y aplican las transacciones basándose en los GTIDs -->  
  Los esclavos registran los GTIDs aplicados en su propio conjunto GTID Execute
```
#### **Consultar GTID**
Al igual que al consultar Bin-logs podemos realizar las siguientes querys para interactuar con la información de GTID.    

- Ver si el estado/modo de GTID: 
``` sql
  SHOW VARIABLES LIKE 'gtid_mode';  -- Obtendremos:
  +---------------+-------+
  | Variable_name | Value |
  +---------------+-------+
  | gtid_mode     | ON    |
  +---------------+-------+
```
- Ver el conjunto de GTID ejecutados:  
``` sql
  SHOW VARIABLES LIKE 'gtid_executed'; -- Obtendremos:
  +---------------+----------------------------------------------------------------------------------+
  | Variable_name | Value                                                                            |
  +---------------+----------------------------------------------------------------------------------+
  | gtid_executed | 538bf22c-f710-11ef-8aa0-0242c0a83002:1-5, 549f7ae8-f710-11ef-92aa-0242c0a83003:1 |
  +---------------+----------------------------------------------------------------------------------+
```
- Ver el conjunto de GTID purgados (eliminados):
``` sql
  SHOW GLOBAL VARIABLES LIKE 'gtid_purged';    -- Obtendremos:
  +---------------+-------+
  | Variable_name | Value |
  +---------------+-------+
  | gtid_purged   |       |
  +---------------+-------+
```
-  Ver GTID en replicación
``` sql
  SHOW BINARY LOG STATUS -- Obtendremos:
+------------------+----------+--------------+------------------+---------------------------------------------+
| File             | Position | Binlog_Do_DB | Binlog_Ignore_DB | Executed_Gtid_Set                           |
+------------------+----------+--------------+------------------+---------------------------------------------+
| mysql-bin.000001 |     2593 |              |                  | 538bf22c-f710-11ef-8aa0-0242c0a83002:1-5,   |
|                  |          |              |                  | 549f7ae8-f710-11ef-92aa-0242c0a83003:1      |
+------------------+----------+--------------+------------------+---------------------------------------------+

  Nota: Es un único registro, separe en una línea adicional para que sea mas fácil de visualizar y no se deforme.   
```
#### Relación y Diferencias entre Bin-Log y GTID 
El binlog y los GTID están estrechamente relacionados ya que ambos son fundamentales para la replicación y la recuperación de datos.    
Sin embargo, cumplen roles diferentes:

- **Bin-Log**:       
  El binlog es el registro físico de los eventos que ocurren en la base de datos.  
  Se clasifica según el formato de registro (Statement-Based, Row-Based o Mixed).   
  Los esclavos usan posiciones en el binlog para replicar.   
  Para recuperación de datos se utiliza las posiciones basadas en el tiempo.

- **GTID**:       
  Los GTID son identificadores únicos que se asignan a cada transacción registrada en el binlog.     
  Su uso puede variar según el modo de operación (ON, OFF, OFF_PERMISSIVE).   
  Los esclavos usan GTIDs para identificar y aplicar transacciones.  
  Para recuperación de datos se usa el valor GTID.

En un entorno de replicación con GTID, los esclavos utilizan los GTID para identificar y aplicar transacciones, en lugar de depender de posiciones específicas en el binlog.     
Esto simplifica la gestión de la replicación y mejora la consistencia entre servidores.

### **Canales de Replicación**
Son una característica de MySQL que permite configurar múltiples flujos de replicación en un solo servidor esclavo.    
Cada canal es independiente y puede replicar datos desde un servidor maestro diferente.   

Un esclavo puede recibir datos de múltiples maestros, cada uno a través de un canal diferente.   
Cada canal tiene su propio estado, archivos de relay log y configuración.   
Permite replicar diferentes bases de datos o tablas desde diferentes maestros.   
 
La creación de un canal de replicación se ve de la siguiente manera (Es una query):  
``` sql 
    CHANGE REPLICATION SOURCE TO  
      SOURCE_HOST=mysql_master_1,   
      SOURCE_PORT=3306,   
      SOURCE_USER='rep_user',   
      SOURCE_PASSWORD='rep_user_P4ssW0Rd.',   
      SOURCE_AUTO_POSITION=1,  
      GET_SOURCE_PUBLIC_KEY=1  
    FOR CHANNEL 'master_N';  -- N podría ser el número de nodo
```   

Donde se define el nombre de canal como 'master' pero puede ser cualquier otro.  
La definición de los distintos componentes de la query son explicadas mas adelante.

> [!TIP]    
> ¿Qué sucede si no se utilizan canales de replicación?  
> Solo se puede replicar desde un único maestro (generando limitación, pero útil en maestro-esclavo con un solo maestro), pero es más simple ya que no genera complejidad de configuración y monitoreo.

Dado estos datos solo se utilizará los canales de replicación cuando se necesite replicar datos desde múltiples maestros ó si se necesita aislar la replicación de diferentes bases de datos o tablas.   

### **Credenciales** 
Para este proyecto las credenciales del usuario root son:
  - **USER**=root
  - **PASSWORD**=Mysql_p4ssw0rd2025

### **MySQL Replication Group**
Si bien se habló un poco de esto más arriba en la sección "Topologías", me gustaría agregar algunos detalles.

- **Replicación Multicanal**    
  Esta replicación se basa en un enfoque multicanal, que como se menciono anteriormente  significa que cada nodo participa en la replicación no solo de los datos, sino también en el mecanismo de consenso para aceptar cambios.    
  La replicación se realiza de manera multicanal en paralelo, lo que asegura que el proceso de replicación sea eficiente y rápido.    

- **Consenso y Quórum**      
  Es un principio fundamental para la replicación en grupo.    
  Los nodos del grupo deben llegar a un acuerdo sobre si una transacción es válida antes de que esta se aplique en la base de datos.

  El quórum es la base para determinar cuántos nodos necesitan estar disponibles para que el sistema siga funcionando correctamente.    
  El número de nodos que necesita estar disponible depende del total de nodos en el grupo.    
  El quórum se calcula generalmente con la siguiente fórmula:  ⌊N/2⌋ + 1 
  Donde N es el número total de nodos y ⌊N/2⌋ es el valor entero de la división de N entre 2.     

  Por ejemplo:
    - Con 3 nodos en el grupo, el quorum es 2.
    - Con 5 nodos, el quórum es 3.

  El quórum asegura que si un número suficiente de nodos está disponible, el grupo puede continuar con las operaciones de escritura y mantener la consistencia de los datos.

- **Tolerancia a Fallos**   
  En este entorno los nodos que fallan pueden ser automáticamente detectados y el sistema continuará funcionando con los nodos restantes, siempre y cuando se mantenga el quorum.    
  Por ejemplo, con 3 nodos en el grupo, el sistema puede tolerar 1 nodo caído sin interrumpir las operaciones de escritura ya que el quorum sigue siendo alcanzado.

> [!TIP]   
> Cuando inicia la replicación en grupo (sin importar su modo) se menciona la cantidad de nodos caídos que puede tolerar.   

  - **Auto-Failover**  
    Mecanismo automático que promueve un nuevo nodo como maestro cuando el nodo primario actual falla.  

  - **Split-Brain**  
    Es una condición de fallo donde los nodos del sistema se dividen en dos o más grupos que no pueden comunicarse entre sí.    
    Como resultado, ambos grupos pueden continuar operando independientemente, lo que puede llevar a inconsistencias de datos o conflictos.   
    En nuestro contexto un split-brain ocurre cuando dos o más nodos del grupo se "desconocen" entre sí debido a fallos de red o particionamiento (confusión sobre cuál nodo es el principal) y cada grupo intenta actuar como el nodo principal de forma independiente.    
    Esta confusión lleva a una inconsistencia de datos ya que se crea dos versiones diferentes de la base de datos (una en cada partición de la red).

    La replicación en grupo de MySQL resuelve esto a través de:
    1. **Consenso y Quórum**:  
    Esto garantiza que el sistema pueda tomar decisiones sobre cuál nodo es el "líder" o el nodo principal y también asegura que las transacciones solo se apliquen cuando la mayoría de los nodos del grupo (es decir, el quorum) haya acordado que es válido.

    2. **Evitar Escrituras en Particiones Aisladas**  
        - **Single-Primary**:    
        Solo permite que un nodo sea el primario para las escrituras.     
        Si un nodo primario se desconecta del grupo (por partición de red), otros nodos del grupo no podrán realizar escrituras hasta que el nodo primario se recupere o un nuevo líder sea elegido.
        
        - **Multi-Primary**:    
        Cualquier nodo puede aceptar escrituras, pero si una partición de red provoca que dos grupos operen de manera independiente, los nodos aislados no podrán realizar operaciones de escritura hasta que la partición se resuelva y el sistema pueda volver a un estado consistente.

    3. **Recuperación Automática y Reunificación de Particiones**     
    Cuando se resuelve una partición de red (es decir, cuando los nodos pueden comunicarse de nuevo) realiza un proceso de reconciliación de datos.    
    Durante este proceso el sistema asegura que no haya conflictos de datos y que las bases de datos en todos los nodos sean consistentes.    
    En el caso de multi-primary, si se detectan conflictos de datos, el sistema puede resolver automáticamente los conflictos basándose en reglas predefinidas (por ejemplo, priorizar un nodo sobre otro).    
    Si no puede resolver el conflicto, puede requerir intervención manual.    

#### **Requerimientos**    
Para implementar esta modelo de replicación se deben cumplir varios requisitos tanto a nivel de infraestructura como de configuración en cada instancia de servidor.

#### **Infraestructura**

- **Motor de almacenamiento InnoDB**:  
  Se requiere el uso de InnoDB para almacenar los datos ya que es un motor transaccional que permite gestionar conflictos de manera optimista y asegura la coherencia en todo el grupo.     
  No se pueden usar otros motores de almacenamiento, como MyISAM, BLACKHOLE, o MEMORY, para la replicación de grupo.

- **Claves primarias**:  
  Todas las tablas replicadas deben tener una clave primaria o equivalente (clave única no nula).    
  Esto es necesario para identificar de manera única las filas y gestionar los conflictos de transacciones entre nodos del grupo.

- **Rendimiento de la red**:      
  Se debe garantizar una comunicación constante y bidireccional entre todos los miembros del grupo.    
  La latencia y el ancho de banda de la red afectan el rendimiento de la replicación.   
  El uso de IPv4 o IPv6 y la posibilidad de usar una VPN están permitidos.

#### **Configuración de la instancia del servidor** (my.cnf)
Deben aplicarse ciertas configuraciones en el archivo de configuración my.cnf, esto son:
- **Identificador de servidor único**:       
  Cada servidor debe tener un server_id único, un número entero entre 1 y (2^32)-1, para evitar conflictos de identificación en la replicación.
- **Registro binario activo**:  
  El registro binario debe estar habilitado (log-bin) ya que se depende de él para replicar los cambios entre los servidores.
- **Actualizaciones de réplicas registradas**:  
  Debe activarse la opción log_replica_updates=ON para registrar las transacciones que se reciben de otros miembros del grupo.
- **Formato de fila de registro binario**:  
  Debe configurarse binlog_format=ROW ya que se depende del formato de fila para propagar los cambios de manera consistente y gestionar conflictos.
- **Identificadores de transacciones globales (GTID)**:  
  La replicación de grupo requiere gtid_mode=ON y enforce_gtid_consistency=ON para seguir el seguimiento de las transacciones mediante GTID.
- **Cifrado de tabla predeterminado**:  
  Todos los miembros del grupo deben tener el mismo valor para default_table_encryption (ya sea activado o desactivado).
- **Nombres de tabla en minúsculas**:  
  La opción lower_case_table_names debe ser consistente en todos los miembros del grupo.
- **Aplicadores multiproceso**:  
  Los miembros pueden configurarse para aplicar transacciones en paralelo utilizando replica_parallel_workers, lo que mejora el rendimiento.    
  Por defecto, se habilitan hasta 4 hilos para aplicar transacciones en paralelo.
- **Transacciones XA independientes**:      
  MySQL 8.4 y versiones posteriores admiten transacciones XA independientes.    
  La variable xa_detach_on_prepare debe estar activada (ON) lo que permite que las transacciones XA se gestionen de manera independiente de la conexión actual.

### **AdminAPI**
Es una interfaz de programación de aplicaciones (API) proporcionada por MySQL para simplificar la administración y operación de configuraciones avanzadas de bases de datos, como clústeres y réplicas.    
Está integrada en MySQL Shell (que es la herramienta de línea de comandos para MySQL).    
Permite a los administradores de bases de datos realizar tareas complejas de manera más sencilla y automatizada, como la creación, configuración y gestión de clústeres de MySQL.

En nuestro caso se utiliza para poder utilizar MySQL Router configurando InnoDB Cluster (después de haber configurado la replicación en grupo).

### **InnoDB Cluster**
Es una solución de alta disponibilidad y escalabilidad para MySQL.    
Combina varias tecnologías de MySQL como la replicación en grupo, MySQL Router y AdminAPI, para proporcionar un entorno de clúster robusto y fácil de gestionar.  
Al utilizar la replicación en grupo se puede mantener múltiples instancias de MySQL sincronizadas permitiendo la tolerancia a fallos, escalado dinámico, recuperación automática de fallos y se garantiza que todos los nodos del clúster tengan los mismos datos en todo momento.    

## **MySQL Router**
Es un servicio ligero que actúa como intermediario entre las aplicaciones y los servidores de bases de datos MySQL.   
Su función principal es enrutar las conexiones de las aplicaciones a los nodos adecuados en un clúster o configuración de replicación.    
Distribuye las consultas entre los nodos disponibles para mejorar el rendimiento, redirige automáticamente las conexiones a un nodo disponible en caso de fallo y facilita la adición o eliminación de nodos sin afectar a las aplicaciones.    
Es totalmente transparente para las aplicaciones ya que estas no necesitan saber la topología del clúster, MySQL Router maneja la redirección.    
De esta forma se podría tener en la capa de aplicación una única IP de acceso a la base de datos y MySQL Router se encargará de balancear las consultas al nodo más libre ó en caso de falla redefinir a un nuevo nodo primario.

Para utilizar MySQL Router se crea el usuario con las credenciales:
- **USER**=router_user
- **PASSWORD**=router_P4ssw0rd

Con los siguientes privilegios:
- **REPLICATION CLIENT**: Permite ejecutar comandos relacionados con la replicación.
- **CONNECTION_ADMIN**: Permite gestionar conexiones en el servidor MySQL.
- **BACKUP_ADMIN**: Permite realizar operaciones de copia de seguridad y restauración.

Además se da todos los privilegios al usuario router_user para la tabla: "mysql_innodb_cluster_metadata".

> [!TIP]    
> Puede encontrar este script en "./data/mysql/scripts/sql/general/usuario_mysql_router.sql"

En el proyecto se utilizan estos 3 servicios mencionados (AdminAPI, InnoDB Cluster y MySQL Router) para permitir en una capa de aplicación la enrutación (MySQL Router) de las conexiones de las aplicaciones al clúster (InnoDB Cluster) creado con AdminAPI.    
Eso si, inicialmente se configura la replicación en grupo de forma manual (ya que debe establecerse el uso de MySQL Router en conf.dat con la propiedad USE_MYSQL_ROUTER=1, en caso que se configure con un valor igual a cero simplemente se evita la interacción con estos servicios.   
En caso de habilitarse, luego de la configuración manual con el script ejecutar_proyecto.sh, se crea el cluster innoDB con AdminAPI y luego se inicia y configura MySQL Router).

> [!NOTE]  
> Inicialmente dude en sí utilizar ProxySQL (que ofrece optimización de consultas, balanceo de carga y caching) en vez de MySQL Router pero por la naturaleza del proyecto y los casos de usos que existen para ProxySQL me pareció suficiente MySQL Router, ademas de que esta diseñado específicamente para MySQL y su ecosistema.

## **Implementación de los modelos de replicación en MySQL**
Para implementar los distintos modelos es necesario definir si se va a usar Bin-Log o GTID.    
A excepción del modelo maestro-esclavo que se utilizará el bin-log para el resto se utilizará GTID.    
Todas las implementaciones realizadas permiten el escalado horizontal.

### **Abstracción General**
Luego de esta decisión hay ciertas abstracciones que se cumplen para todas las implementaciones:
- **My.cnf**:      
  Debe cargarse el archivo de configuración para cada tipo de modelo de replicación. 
  En este proyecto cada my.cnf se encuentra en su respectiva carpeta en "./data/mysql/conf/".   
  El mismo cuenta con las propiedades necesarias para implementar la replicación y también para implementar el nivel de sincronización requerido.    
  Aun así el archivo de configuración por sí solo no es totalmente funcional ya que la mayoría de las veces requiere de que se configure valores de acuerdo al servidor que se encuentra, dado que el proyecto aborda esta problemática de forma automatizada en cada caso se encarga su respectivo script de configuración.

- **Usuario replicador**:   
  Debe crearse en cada servidor el usuario con privilegios de replicación necesario para cada modelo.  
  Para cada caso se utilizará el mismo:
  - **USER**:'rep_user'  
  - **PASSWORD**='rep_user_P4ssW0Rd.'  
  
> [!IMPORTANT]     
> Ignorar las comillas simples, es para que se note que no hay ningún espacio entre los caracteres.   

  Se contendrá el privilegio:
  - **REPLICATION SLAVE**: Permite actuar como un esclavo de replicación.  

  Pero se puede tener (en el caso de la replicación en grupo) los privilegios:  
  - **CONNECTION_ADMIN** : Permite gestionar conexiones en el servidor MySQL.
  - **BACKUP_ADMIN** : Permite realizar operaciones de copia de seguridad y restauración.
  - **GROUP_REPLICATION_STREAM**: Permite participar en la replicación en grupo.

- **Configurar parámetros de replicación**:   
  En todos los casos hay que configurar y establecer los parámetros de replicación aunque en cada topología difiere un poco, es necesario definir el usuario y contraseña encargado de la replicación a la fuente y puerto establecido.    
  Luego difiere algunos puntos según el método de replicación elegido (bin-log ó GTID) donde sería necesario definir en cada caso cosas distintas como el archivo bin-log del cual empezar a replicar y en que posición (método bin-log), otros solo necesitan que se defina que se encargue de forma autónoma de la posición del bin-log (GTID), tambíen en algunos es necesario definir el nombre de canal de replicación para que la replicación pueda llevarse a cabo.

- **Bootstrapping**:    
El Bootstrapping es el arranque de cada nodo según su tipo.

- **Nivel de sincronización**:   
  MySQL por defecto funciona en modo asincrónico, para cambiar este nivel debe instalarse el plugin "semisync_source.so" y establecer las distintas propiedades establecidas en la documentación de MySQL como el tiempo de espera de sincronización, cuantos nodos debe esperarse una confirmación, etc.     
  Un detalle importante de este caso es que se debe haber configurado ya la replicación y haber arrancado las réplicas antes de configurar un nivel distinto al async.      

> [!CAUTION]    
> Tenga en cuenta que pasar el archivo de configuración de MySQL con el plugin establecido y las propiedades a ser utilizadas la primera vez va a hacer que el servidor de MySQL genere un error fatal y se cierre.   
> Verá que los contenedores no podrán estar en funcionamiento más de 2 segundos.      
> Esto sucede porque MySQL necesita reiniciarse luego de instalar el plugin para empezar a configurar las propiedades establecidas.    


> [!IMPORTANT]     
> En el proyecto siempre se hace la configuración de cada modelo antes de crear la base de datos, crear las tablas e insertar los datos.    
> Este NO ES un detalle menor, siempre que se configure algún modelo de replicación TODOS los nodos deben estar en el mismo punto.    
> Si por ejemplo, tiene la base de datos, las tablas e inserciones pero algunos de los nodos tienen registros pendientes debe actualizar al mismo estado de todos los nodos.    
> Para lograr este cometido puede usar mysqldump (herramienta propia de mysql para exportar datos, estructuras de tablas y otros objetos de la base de datos en un archivo SQL que puede ser restaurado) para lograr este cometido.    
> En caso que los nodos internamente sean distintos no se va a poder lograr replicar, lanzando un error.

A continuación se va a explicar como llevar a cabo la implementación de cada modelo de replicación.    
La explicación es teórica y es el mismo proceso que se va a realizar en el script ejecutar_proyecto.sh para cada tipo de topología solo que en este el proceso es totalmente automatizado.

### **Implementación Manual**

#### **Replicación Maestro-Esclavo (Master-Slave)**
La implementación de esta topología es bastante simple.  
En el proyecto se implementa de la siguiente manera: 
  - Se crea 1 nodo maestro 
  - Se crean [1-9] nodos esclavos. 

El método de replicación es a través de Bin-Log, con una direccionalidad unidireccional y dado que se utiliza un único nodo maestro no se utilizan canales de replicación.    
El nivel de sincronización inicial es el predeterminado de mysql (async) y por ende la consistencia será eventual.    
El alcance es completo (se replica todos los datos).

Los pasos seguidos son los siguiente:
- **Creación del usuario encargado de la replicación en cada servidor**      
  Exactamente como se mencionó arriba ("Usuario replicador").  
  Se crea el usuario 'rep_user' (password: rep_user_P4ssW0Rd.) con el privilegio: REPLICATION SLAVE

- **Se configura y carga my.cnf para cada nodo**      
  La configuración necesaria para my.cnf es casi idéntica para los dos tipos de nodos, a excepción que el nodo esclavo debe tener la propiedad read_only=1.    
  Una vez cargado debe reiniciarse cada nodo.

- **Se configura los parámetros de replicación basados en bin-logs**       
  Como se utiliza el método por bin-log debe obtener el nombre del bin-log y la posición del NODO MAESTRO.      
  Estos datos deben almacenarse ya que hay que configurar estos valores en cada nodo esclavo (a través del CHANGE REPLICATION SOURCE).        
  Para obtener estos valores en el nodo maestro se debe consultar:      

  ``` sql
    SHOW BINARY LOG STATUS; -- Los valores a almacenar son: "File" y "Position". 
    +---------------+----------+--------------+------------------+-------------------+
    | File          | Position | Binlog_Do_DB | Binlog_Ignore_DB | Executed_Gtid_Set |
    +---------------+----------+--------------+------------------+-------------------+
    | binlog.000002 |     2067 |              |                  |                   |
    +---------------+----------+--------------+------------------+-------------------+
  ``` 
  Por último se debe ejecutar en cada nodo replica el Change Replication Source:   

  ``` sql
    CHANGE REPLICATION SOURCE TO  
      SOURCE_HOST=HOST_MAESTRO, -- Define la dirección del servidor maestro.  
      SOURCE_PORT=3306,  -- Define el puerto del servidor maestro   
      SOURCE_USER='rep_user', -- Define el usuario con permisos de replicación en el maestro.  
      SOURCE_PASSWORD='rep_user_P4ssW0Rd.',  -- Define la contraseña del usuario con permisos de replicación en el maestro.  
      SOURCE_LOG_FILE=NOMBRE_ARCHIVO_BIN_LOG,  -- Define el archivo binlog desde el cual comenzar la replicación.    
      SOURCE_LOG_POS=POSICION,  --  Define la posición en el archivo binlog desde la cual comenzar la replicación.    
      GET_SOURCE_PUBLIC_KEY=1;  -- Se solicita la clave pública del maestro para autenticación cifrada.  
  ``` 

- **Se realiza el Bootstrapping**      
  En cada nodo esclavo se ejecuta la query:     
  ``` sql
    START REPLICA;
  ``` 

- [OPCIONAL] **Cambiar nivel de sincronización** a semi-sync (o el intento de sync)  
  Una vez realizado la configuración si se quiere cambiar el nivel de sincronización lo que se de hacer es lo siguiente:     
  - Pausar la replicación (si esta iniciada).
  - Se debe agregar el plugin (en plugin_load_add): "semisync_source.so" a my.cnf
  - Reiniciar el nodo.
  - Se debe agregar las propiedades:
    - rpl_semi_sync_source_enabled=ON
    - rpl_semi_sync_source_timeout=10000 (puede cambiarse a un valor mayor)
    - rpl_semi_sync_source_wait_for_replica_count=1 (puede cambiarse a un valor mayor)

  - Por último se debe reiniciar cada servidor y  arrancar (Bootstrapping) de nuevo las replicas.  
      Este paso es igual para todas las implementaciones.

  - Si desea verificar consulte: 
    ``` sql
      SHOW GLOBAL VARIABLES LIKE 'rpl_semi_sync%';   
    ``` 
<!-- <p align="center"> <img src="./images/verificar_nivel_semi-sync_ON.png"  width="auto" height="auto"> </p>   -->
<p align="center"> <img src="https://i.ibb.co/Jjf62Y0t/verificar-nivel-semi-sync-ON.png"  width="auto" height="auto"> </p>  

[link imagen](https://i.ibb.co/Jjf62Y0t/verificar-nivel-semi-sync-ON.png)

> [!NOTE]   
> "timeout" hace referencia al tiempo de espera a que todos los nodos hayan recibido las actualizaciones.   
> "replica_count" es la cantidad de nodos que debe esperar.   

#### **Replicación Maestro-Maestro (Master-Master)**
En este modelo se implementa de la siguiente manera: 
  - Se utilizan 2 nodo maestro.
  - El método de replicación es a través del uso de GTID.
  - La direccionalidad será bidireccional .
  - Se utilizan canales de replicación.    
  - El nivel de sincronización inicial es el predeterminado de mysql (async) y por ende la consistencia será eventual.   
  - El alcance es completo (se replican todos los datos).

Los pasos seguidos son los siguiente:
1. **Creación del usuario encargado de la replicación en cada servidor**     
  Exactamente igual a la topología anterior.

2. **Se configura y carga my.cnf para cada nodo**     
  La configuración necesaria para esta topología debe contener:     
    ``` bash
      gtid_mode=ON                       # Habilita el uso de GTID.   
      
      enforce-gtid-consistency=true      # Asegura que todas las transacciones sean compatibles con GTID.   
      
      binlog_format=row                  # Define el formato en el que se registran los eventos en el binlog.  
      
      slave-skip-errors=1396,1133        # Ignora errores específicos durante la replicación.
      
      log_replica_updates=ON             # Hace que el servidor registre en su propio binlog los cambios que ha aplicado desde el maestro. 
                                        # Es esencial para garantizar que los cambios se propaguen correctamente entre ambos servidores.
                                        
      replicate-same-server-id=false     # Evita que un servidor replique eventos que él mismo generó.
      
      auto_increment_increment=2         # Define el incremento para los valores de las columnas AUTO_INCREMENT.   
                                        # Debe ser igual a la cantidad de nodos maestros.
                                        
      auto_increment_offset=NODO_NUMERO  # Define el valor inicial para las columnas AUTO_INCREMENT.  
                                        # En combinación con auto_increment_increment, esta propiedad asegura que cada servidor 
                                        #  comience con un valor diferente. 
                                        # NODO_NUMERO dado que son dos nodos valdrá 1 ó 2.
    ```

> [!NOTE]  
> Es importante saltar los errores 1396 y 1133. Si no se hace esto la replicación a veces funciona y a veces no.     
> Parece que el problema se genera cuando se tiene usuarios con privilegios de replicación con el mismo nombre en los servidores maestros haciendo que la replicación falle en ciertos casos.     
> Para evitar tener que estar creando un nuevo nombre de usuario para cada nodo simplemente se salta el error.    
> No hay perdidas de información ni la generación de otras fallas al aplicar esta solución.    

  3. **Se configura los parámetros de replicación para cada nodo**:  
    En cada nodo se debe configurar de la siguiente forma: 
      ``` sql
        CHANGE REPLICATION SOURCE TO  
          SOURCE_HOST=HOST_MAESTRO_N, -- N seria el OTRO maestro es decir, si este es maestro_1 debe ser maestro_2    
          SOURCE_PORT=3306,  
          SOURCE_USER='rep_user',  
          SOURCE_PASSWORD='rep_user_P4ssW0Rd.',  
          SOURCE_AUTO_POSITION=1,  -- A diferencia de bin-log no hay que pasarle la posición  
          GET_SOURCE_PUBLIC_KEY=1  
        FOR CHANNEL 'master_M'; -- M seria el valor de este nodo. Si es maestro 1 entonces el canal es: 'master_1'   
      ```
      Para el otro nodo maestro SOURCE_HOST seria 'HOST_MAESTRO_1' (si este nodo es el maestro 2) y FOR CHANNEL el valor seria 'master_2'.

  4. **Reiniciar**    
    Se reinicia cada nodo.

  5. **Bootstrapping**                   
    En cada nodo esclavo se ejecuta la query:     
      ``` sql 
      START REPLICA FOR CHANNEL 'master_N';  -- Donde N en este caso sería 1 (maestros 1) ó 2 (maestro 2).
      ```

  6. [OPCIONAL] **Verificar replica**       
    Si desea verificar la replica puede ejecutar la query     
      ``` sql
      SHOW REPLICA STATUS FOR CHANNEL 'master_N'\G -- Donde N sería 1 ó 2.  

      Si observa los siguientes casos es que la replica esta funcionando:
        - Replica_IO_State: Waiting for source to send event 
        - Replica_IO_Running: Yes
        - Replica_SQL_Running: Yes 
        - Last_Errno: 0
        - Last_Error: 
        - Last_IO_Errno: 0
        - Last_IO_Error:
        - Last_SQL_Errno: 0 
        - Last_SQL_Error:  
        - Replica_SQL_Running_State: Replica has read all relay log; waiting for more updates  
        - Last_IO_Error_Timestamp:
        - Last_SQL_Error_Timestamp:   
        
        Haga esto en cada maestro para confirmar el correcto funcionamiento.
      ```
#### **Replicación Circular**
En el proyecto la topología circular se configura igual que el maestro-maestro pero con algunos detalles, ahora en vez de tener 2 maestros se tiene de 2 a 9.

Imagine que se va a configurar 3 nodos: El nodo A, el nodo B y el nodo C.  

La única diferencia sustancial con la topología maestro-maestro es en el punto 2 y 3.  
Ahora cuando configure de my.cnf la propiedad auto_increment_increment la misma deberá ser asignada el valor total de los nodos (3)  a replicar.  
Luego para el punto 3:  
Para configurar la query "CHANGE REPLICATION SOURCE TO": 
  - El nodo A en su propiedad SOURCE_HOST debera apuntar al nodo B.  
  - El nodo B en su propiedad SOURCE_HOST debera apuntar al nodo C.  
  - El nodo C en su propiedad SOURCE_HOST debera apuntar al nodo A.  
De esta forma se logra la replicación circular.

#### **Replicación de Grupo (Group Replication)**   
Para la implementación en grupo se implementará un mínimo de 3 nodos y un máximo de 9.    
El máximo es obligatorio (poy MySQL) por cada grupo de replicación, el mínimo si bien no es obligatorio no tiene sentido tener 1 ó 2 nodos ya que la gracia de esta implementación es la alta disponibilidad, la solución del failover y los consensos 

> [!NOTE]   
> Si se quiere utilizar MySQL Router debe generarse un Cluster Inno DB, es obligatorio tener mínimo 3 nodos.   

Como se habló en secciones anteriores, este modelo de replicación tiene sus requerimientos de configuración de my.cnf.  
La misma se puede abstraer la mayor parte para los dos modos:  
  ``` bash
  disabled_storage_engines="MyISAM,BLACKHOLE,FEDERATED,ARCHIVE,MEMORY"

  gtid_mode=ON

  enforce_gtid_consistency=ON

  plugin_load_add="group_replication.so"                                   #  plugin necesario para habilitar la replicación en grupo.    

  group_replication_group_name=UN_UUID_VALIDO                              # Nombre del grupo de replicación, que es un identificador único 
                                                                           #  que permite a los nodos reconocer y unirse
                                                                           # al mismo grupo de replicación. 

  group_replication_start_on_boot=OFF                                      # Define si la replicación de grupo debe iniciarse automáticamente
                                                                           #  cuando el servidor se inicia.     
                                                                          
  group_replication_local_address=HOST_DEL_NODO_ACTUAL:33061               # Define la dirección de red local que el nodo utilizará para 
                                                                           #  comunicarse con otros nodos del grupo.

  group_replication_group_seeds=HOST_1:33061,HOST_2:33061,...,HOST_9:33061 # Especifica los nodos semilla del grupo de replicación, 
                                                                           # es decir, los nodos con los que un nuevo nodo puede 
                                                                           # establecer la conexión inicial al unirse al grupo.     

  group_replication_bootstrap_group=OFF                                    # Define si el nodo debe actuar como el nodo bootstrap (nodo inicial) 
                                                                           # cuando se arranca un grupo de replicación.   

  log_replica_updates=ON                                                   # Habilita el registro de las transacciones
                                                                           #  que se aplican a las réplicas.       

  log_bin=/var/lib/mysql/mysql-bin.log                                     # Especifica la ubicación y el nombre del archivo de registro binario.  

  binlog_format=row                                                        # Define el formato del registro binario.    

  binlog_checksum=NONE                                                     # Define si se debe utilizar un checksum para los registros binarios.      
  ```

> [!IMPORTANT]         
> (1)      
> Si se quiere el nivel semi-sync debe agregarse los plugins de esta manera en el archivo de configuración:     
> plugin_load_add="group_replication.so;semisync_source.so" (separados por ';').     
> No agregue las propiedades "rpl_semi_sync_..." encargadas de la sincronización desde el inicio ya que va a generar error.       
> Esto sucede ya que al instalar un plugin y no reiniciarse el nodo el mismo no es capaz de configurar las propiedades del plugin, generando un error fatal.    
>
> (2)     
> En cada my.cnf de cada nodo el host del nodo debe estar definido en group_replication_local_address.
>
> (3)      
> En todos los my.cnf debe tener definida las mismas semillas, en caso de agregar (o quitar) nodos:          
>  - Frene la replicación,            
>  - Modifique los group_replication_group_seeds de cada nodo agregando (o quitando) los host necesarios          
>  - Reinicie el servicio           
>  - Genere nuevamente el Bootstrapping.   
>
> (4)     
> En MySQL 8.X, el puerto 33061 está asociado con el MySQL X Plugin, que habilita la funcionalidad de MySQL X DevAPI.    
> Este puerto se utiliza para las conexiones basadas en el protocolo "X Protocol", que es una extensión moderna de MySQL diseñada para soportar operaciones más avanzadas, como el uso de documentos JSON, consultas NoSQL y otras características orientadas a desarrolladores.      
> El X Plugin suele estar habilitado por defecto, lo que significa que el puerto 33061 estará activo y escuchando conexiones, a menos que lo hayas desactivado explícitamente en la configuración.     
> Para verificar si el X Plugin está activo se debe ejecutar la siguiente consulta en MySQL:    
> SHOW PLUGINS; 
> Deberías ver los plugins "mysqlx" y "mysqlx_cache_cleaner "con estado "ACTIVE".  
> <img src="https://i.ibb.co/QFnhJBYr/ejemplo-visualizacion-plugin-mysql-x.png"  width="auto" height="auto">     
>    
> Por si te preguntas la diferencia entre MySQL AdminAPI y X DevAPI, el primero tiene como propósito gestionar y administrar clústeres de MySQL y su infraestructura (a través de MySQL Shell), mientras que el propósito del segundo es interactuar con datos, tanto relacionales como documentos JSON en MySQL a través del MySQL Shell pero usando el protocolo "X Protocol".

<!-- > <img src="./images/ejemplo_visualizacion_plugin_mysql_x.png"  width="auto" height="auto"> -->
[link imagen](https://i.ibb.co/QFnhJBYr/ejemplo-visualizacion-plugin-mysql-x.png)

#### **Modo Single-Primary**

1. **Cargar y configurar my.cnf**  
  Además de las configuraciones mencionadas antes se debe tener las siguientes:
  ``` bash
    group_replication_single_primary_mode=ON # Habilita el modo Single-Primary para la replicación de grupo.  

    group_replication_enforce_update_everywhere_checks=OFF # Determina si se deben hacer comprobaciones rigurosas para asegurar que
                                                           # las actualizaciones se realicen en todos los nodos del grupo.
  ``` 
2. **Se reinicia cada nodo**
    
3. **Crear usuario replicador**  
  A diferencia de las otros topologías que el usuario replicador tenía el privilegio de "REPLICATION SLAVE" ahora debe agregarse los privilegios: "CONNECTION_ADMIN", "BACKUP_ADMIN" y "GROUP_REPLICATION_STREAM".

  Un detalle a tener en cuenta que para evitar problemas al momento de crear la query frene el LOG_BIN, cree el usuario y vuelva a activar el LOG_BIN. Por ejemplo la query para cada nodo sería:   

  ``` sql
    SET SQL_LOG_BIN=0;   
    CREATE USER 'rep_user'@'%' IDENTIFIED BY 'rep_user_P4ssW0Rd.';   
    GRANT REPLICATION SLAVE, CONNECTION_ADMIN, BACKUP_ADMIN, GROUP_REPLICATION_STREAM ON *.* TO 'rep_user'@'%';   
    FLUSH PRIVILEGES;   
    SET SQL_LOG_BIN=1;  
  ``` 

4. **Configurar parámetros de replicación en cada nodo**

``` sql
  CHANGE REPLICATION SOURCE TO 
    SOURCE_USER="rep_user", 
    SOURCE_PASSWORD="rep_user_P4ssW0Rd." 
  FOR CHANNEL "group_replication_recovery";  
``` 

5. **Bootstrapping**.  
A diferencia de los otros modos ahora tenemos dos casos de arranque
- **Nodo Primario**: Es muy importante que solo se haga una vez y en el nodo primario.
  ``` sql
  SET GLOBAL group_replication_bootstrap_group=ON; 
  START GROUP_REPLICATION; 
  SET GLOBAL group_replication_bootstrap_group=OFF;
  ``` 
  Una vez iniciado la replicación es obligatorio utilizar group_replication_bootstrap_group=OFF;  

- **Nodo secundario**:  
  ``` sql
    START GROUP_REPLICATION;
  ``` 

6. **Verificar grupo de replicación**:

    ``` sql
      SELECT * FROM performance_schema.replication_group_members;
    ``` 
  
Deberá ver algo como esto (según su cantidad de nodos establecidas):
``` sql
  +----------------+-----------+-------------+------------+-------------+-------------+----------------+----------------------------+
  | CHANNEL_NAME   | MEMBER_ID | MEMBER_HOST | MEMBER_PORT| MEMBER_STATE| MEMBER_ROLE | MEMBER_VERSION | MEMBER_COMMUNICATION_STACK |
  +----------------+-----------+-------------+------------+-------------+-------------+----------------+----------------------------+
  | [NOMBRE_CANAL] |  [UN-ID]  |   HOST_1    |     3306   |   ONLINE    | PRIMARY     |      8.4.3     | XCom                       |
  | [NOMBRE_CANAL] |  [UN-ID]  |   HOST_2    |     3306   |   ONLINE    | SECONDARY   |      8.4.3     | XCom                       |
  | [NOMBRE_CANAL] |  [UN-ID]  |   HOST_3    |     3306   |   ONLINE    | SECONDARY   |      8.4.3     | XCom                       |
  | [NOMBRE_CANAL] |  [UN-ID]  |   HOST_4    |     3306   |   ONLINE    | SECONDARY   |      8.4.3     | XCom                       |
  | [NOMBRE_CANAL] |  [UN-ID]  |   HOST_5    |     3306   |   ONLINE    | SECONDARY   |      8.4.3     | XCom                       |
  | [NOMBRE_CANAL] |  [UN-ID]  |   HOST_6    |     3306   |   ONLINE    | SECONDARY   |      8.4.3     | XCom                       |
  +----------------------------+-------------+------------+-------------+-------------+----------------+----------------------------+
  
    NOTA: Los IDs son únicos. Se simplificaron los valores para que se pueda visualizar el cuadro. 
```
  En este ejemplo se tiene 6 nodos, 1 primario y 5 secundarios. 

En caso que luego cree un Clúster Inno DB obtendrá un JSON con la siguiente información:  

``` json
  {
  "clusterName": "prodCluster",
  "defaultReplicaSet": {
      "name": "default",
      "primary": "mysql_master_1:3306",
      "ssl": "DISABLED",
      "status": "OK",
      "statusText": "Cluster is ONLINE and can tolerate up to 2 failures.",
      "topology": {
          "mysql_master_1:3306": {
              "address": "mysql_master_1:3306",
              "memberRole": "PRIMARY",
              "mode": "R/W",
              "readReplicas": {},
              "replicationLag": "applier_queue_applied",
              "role": "HA",
              "status": "ONLINE",
              "version": "8.4.3"
          },
          "mysql_slave_1:3306": {
              "address": "mysql_slave_1:3306",
              "memberRole": "SECONDARY",
              "mode": "R/O",
              "readReplicas": {},
              "replicationLag": "applier_queue_applied",
              "role": "HA",
              "status": "ONLINE",
              "version": "8.4.3"
          },
          "mysql_slave_2:3306": {
              "address": "mysql_slave_2:3306",
              "memberRole": "SECONDARY",
              "mode": "R/O",
              "readReplicas": {},
              "replicationLag": "applier_queue_applied",
              "role": "HA",
              "status": "ONLINE",
              "version": "8.4.3"
          },
          "mysql_slave_3:3306": {
              "address": "mysql_slave_3:3306",
              "memberRole": "SECONDARY",
              "mode": "R/O",
              "readReplicas": {},
              "replicationLag": "applier_queue_applied",
              "role": "HA",
              "status": "ONLINE",
              "version": "8.4.3"
          },
          "mysql_slave_4:3306": {
              "address": "mysql_slave_4:3306",
              "memberRole": "SECONDARY",
              "mode": "R/O",
              "readReplicas": {},
              "replicationLag": "applier_queue_applied",
              "role": "HA",
              "status": "ONLINE",
              "version": "8.4.3"
          },
          "mysql_slave_5:3306": {
              "address": "mysql_slave_5:3306",
              "memberRole": "SECONDARY",
              "mode": "R/O",
              "readReplicas": {},
              "replicationLag": "applier_queue_applied",
              "role": "HA",
              "status": "ONLINE",
              "version": "8.4.3"
          }
      },
      "topologyMode": "Single-Primary"
    },
    "groupInformationSourceMember": "mysql_master_1:3306"
  }

``` 

#### **Modo Multi-Primary**
La configuración del modo Multi-Primary es bastante similar pero debe modificarse el punto 1 (configuración de my.cnf) y el punto 5 (el arranque) en un paso.

1. **Cargar y configurar my.cnf**   
  Además de las configuraciones mencionadas antes se debe tener las siguientes:
  ``` bash
    group_replication_single_primary_mode=OFF   
    group_replication_enforce_update_everywhere_checks=ON 
  ``` 
2. **Bootstrapping**.
  Dado que ahora todos son nodos primarios debe usarse la siguiente query en cada nodo:
    ``` sql
    SET GLOBAL group_replication_bootstrap_group=ON; 
    START GROUP_REPLICATION; 
    SET GLOBAL group_replication_bootstrap_group=OFF;
    ``` 

3. **Verificar grupo de replicación**:

    ``` sql
      SELECT * FROM performance_schema.replication_group_members;
    ``` 
  
Deberá ver algo como esto (según su cantidad de nodos establecidas):
 ``` sql
  +----------------------------+-------------+-------------+--------------+-------------+----------------+----------------------------+
  | CHANNEL_NAME   | MEMBER_ID | MEMBER_HOST | MEMBER_PORT | MEMBER_STATE | MEMBER_ROLE | MEMBER_VERSION | MEMBER_COMMUNICATION_STACK |
  +----------------------------+-------------+-------------+--------------+-------------+----------------+----------------------------+
  | [NOMBRE_CANAL] |  [UN-ID]  |   HOST_1    |        3306 | ONLINE       | PRIMARY     | 8.4.3          | XCom                       |
  | [NOMBRE_CANAL] |  [UN-ID]  |   HOST_2    |        3306 | ONLINE       | PRIMARY     | 8.4.3          | XCom                       |
  | [NOMBRE_CANAL] |  [UN-ID]  |   HOST_3    |        3306 | ONLINE       | PRIMARY     | 8.4.3          | XCom                       |
  | [NOMBRE_CANAL] |  [UN-ID]  |   HOST_4    |        3306 | ONLINE       | PRIMARY     | 8.4.3          | XCom                       |
  | [NOMBRE_CANAL] |  [UN-ID]  |   HOST_5    |        3306 | ONLINE       | PRIMARY     | 8.4.3          | XCom                       |
  | [NOMBRE_CANAL] |  [UN-ID]  |   HOST_6    |        3306 | ONLINE       | PRIMARY     | 8.4.3          | XCom                       |
  +----------------------------+-------------+-------------+--------------+-------------+----------------+----------------------------+
  NOTA: Los IDs son únicos. Se simplificaron los valores para que se pueda visualizar el cuadro. 
  En este ejemplo se tiene 6 nodos primarios. 
 ``` 
En caso que luego cree un Cluster Inno DB obtendrá un JSON con la siguiente información:  

``` json
{
    "clusterName": "prodCluster",
    "defaultReplicaSet": {
        "name": "default",
        "ssl": "DISABLED",
        "status": "OK",
        "statusText": "Cluster is ONLINE and can tolerate up to 2 failures.",
        "topology": {
            "mysql_master_1:3306": {
                "address": "mysql_master_1:3306",
                "memberRole": "PRIMARY",
                "mode": "R/W",
                "readReplicas": {},
                "replicationLag": "applier_queue_applied",
                "role": "HA",
                "status": "ONLINE",
                "version": "8.4.3"
            },
            "mysql_slave_1:3306": {
                "address": "mysql_slave_1:3306",
                "memberRole": "PRIMARY",
                "mode": "R/W",
                "readReplicas": {},
                "replicationLag": "applier_queue_applied",
                "role": "HA",
                "status": "ONLINE",
                "version": "8.4.3"
            },
            "mysql_slave_2:3306": {
                "address": "mysql_slave_2:3306",
                "memberRole": "PRIMARY",
                "mode": "R/W",
                "readReplicas": {},
                "replicationLag": "applier_queue_applied",
                "role": "HA",
                "status": "ONLINE",
                "version": "8.4.3"
            },
            "mysql_slave_3:3306": {
                "address": "mysql_slave_3:3306",
                "memberRole": "PRIMARY",
                "mode": "R/W",
                "readReplicas": {},
                "replicationLag": "applier_queue_applied",
                "role": "HA",
                "status": "ONLINE",
                "version": "8.4.3"
            },
            "mysql_slave_4:3306": {
                "address": "mysql_slave_4:3306",
                "memberRole": "PRIMARY",
                "mode": "R/W",
                "readReplicas": {},
                "replicationLag": "applier_queue_applied",
                "role": "HA",
                "status": "ONLINE",
                "version": "8.4.3"
            },
            "mysql_slave_5:3306": {
                "address": "mysql_slave_5:3306",
                "memberRole": "PRIMARY",
                "mode": "R/W",
                "readReplicas": {},
                "replicationLag": "applier_queue_applied",
                "role": "HA",
                "status": "ONLINE",
                "version": "8.4.3"
            }
        },
        "topologyMode": "Multi-Primary"
    },
    "groupInformationSourceMember": "mysql_master_1:3306"
}

``` 

## **Automatización Del Proyecto**
En las siguientes líneas mostraré el diseño de la automatización de todo el proceso.   
Como habrá notado, hay varios pasos según el tipo de modo de replicación a utilizar, cada uno tiene un conjunto de necesidades que de no proveerse harán fallar de forma catastrófica el servidor.   

Por suerte, hay pasos comunes que permiten simplificar un poco el proceso pero aun asi no son suficientes.   
En un entorno real no se puede definir un conjunto de archivos de configuración para un número finito de nodos, ya que la escalabilidad es fundamental y siempre se agregan o quitan nodos según la necesidad del momento.   

Entonces, eventualmente tendremos que estar modificando el archivo my.cnf y agregar los nodos que necesitemos (por ejemplo, en la replicación en grupo donde debemos definir la semilla, entre otras propiedades), también dependiendo del método de replicación tendremos que obtener valores dinámicos que no conocemos de antemano para configurar los esclavos.  

Dado estos problemas se debe proveer una solución eficiente para escalar los nodos a necesidad (con un máximo de 9), configurar el sistema según el caso de uso, ya sea su topología, nivel de sincronización, direccionalidad, etc, sin necesidad de estar configurando el transfondo del proceso.   
La solución debe proveer un sistema gestor de versiones para casos de fallos o recuperación, nuevamente, debe ser algo simple.     
Cada vez que se realice un cambio debe crearse una snapshot de la versión cambiada y que pueda ser recuperada en el momento deseado, a su vez, debe permitir trazar su linea de tiempo.  

Empezaré hablando del diseño de los servicios a través del archivo "docker-compose.yml" junto a las reglas utilizadas para diseñar el mismo en caso de querer modificarlo manualmente (caso que no recomiendo).   
Luego avanzaremos por las abstracciones realizadas en Python para modelar los distintos nodos (maestro y esclavos) a través de un gestor de los mismos.   
Estos serán utilizados en este proyecto para realizar testeo de las topologías   
Una vez entendido estas necesidades pasaremos a la explicación de los archivos de configuración y backup para luego explicar en profundidad los distintos scripts principales del proyecto.  

## **Definición de los servicios: docker-compose.yml**
El archivo docker-compose.yml sigue un conjunto de reglas necesarias que deben entenderse para realizar cualquier cambio.   
Al abrirlo notará un conjunto de comentarios característico de mis proyectos donde se explica el funcionamiento del archivo.   
Debe seguirse el conjunto de reglas para evitar problemas al utilizar el gestor del proyecto, caso contrario, el mismo fallará.   

### **Orden de los servicios**
La creación de servicios sigue el siguiente orden:
- **Definición de MySQL**
  - Maestros
  - Esclavos
- **Definición de MySQL Router**.
- **Definición de la capa de monitoreo**.
  1. Prometheus
  2. Grafana
  3. Cadvisor   
- **Definición de los volúmenes**.
- **Definición de redes**.
  1. Todos los servicios estan conectados por la misma red: "**net_proyecto_matias_alvarez_replicacion_avanzada_mysql**"

### **Reglas y Lógicas De Diseño**  
En la sección final de la definición de los nodos maestros y esclavos existen una línea esencial que no debe modificarse ni eliminarse:
- "**\#### [INSERTAR NUEVOS MAESTROS DESDE AQUI] ####**"  
- "**\#### [INSERTAR NUEVOS ESCLAVOS DESDE AQUI] ####**"  

La misma es de utilidad para el script configurar_proyecto para la agregación y eliminación de nodos.

La definición de los nodos maestros y nodos esclavos en caso de querer configurarse a mano siguen un conjunto de reglas:  
- Los valores de los puertos
  1. MAESTRO: Siempre **PARES** (empezando por 3306)
  2. ESCLAVOS: Siempre **IMPARES** (empezando por 3307)

- Los valores de los server-id (que definen a cada nodo)
  1. MAESTRO: Siempre **IMPARES** (empezando por 1)
  2. Esclavos: Siempre **PARES**  (empezando por 2)

- Si desea agregar más configuraciones iniciales cuando se inicia algún nodo de MySQL:
  - En la parte de definición "command" debe mantener el mismo en una sola línea. Sin importar que tan largo sea.    
    También debería modificar el script configurar_proyecto.sh en la función "agregar_servicio" en la definición de la variable TEMPLATE que se encarga de almacenar cada nuevo servicio (según el tipo) en el docker-compose.yml.    
    Ya que si luego agrega servicios usando el script este no agregará en el servicio creado las configuraciones iniciales que esperaría.

- Debe agregar/quitar el volumen asociado al servicio en la definición de volúmenes.

Además de estas modificaciones debe tener en cuenta el archivo de configuración conf.dat (./data/mysql/conf) ya que deberá modificar las siguientes propiedades (según que haya modificado):

``` bash
[[SERVICES-INFO]]
MAX_MASTER=CANTIDAD_DE_NODOS_MAESTROS_QUE_DESEA_EJECUTAR # Menor o igual a la cantidad de maestros creados.
MAX_SLAVES=CANTIDAD_DE_NODOS_ESCLAVOS_QUE_DESEA_EJECUTAR # Menor ó igual a la cantidad de esclavos creados.

[[SERVICES-NAMES]]
SERVICES_NAME_MASTER=NOMBRE-SERVICIO-MAESTRO_ (*) (**)
SERVICES_NAME_SLAVE=NOMBRE-SERVICIO-ESCLAVO_ (*) (**)

[[HOST-NAMES]]
HOST_MASTER=NOMBRE-HOST-MASTER_ (*) (**)
HOST_SLAVE=NOMBRE-HOST-SLAVE_ (*) (**)

[[CONF-DATA]]
MASTER_CREADOS=CANTIDAD_DE_NODOS_MAESTROS_DEFINIDO
SLAVES_CREADOS=CANTIDAD_DE_NODOS_ESCLAVOS_DEFINIDO
ULTIMO_PUERTO_MAESTRO=VALOR_DEL_ULTIMO_PUERTO_MAESTRO_ESTABLECIDO
ULTIMO_PUERTO_ESCLAVO=VALOR_DEL_ULTIMO_PUERTO_ESCLAVO_ESTABLECIDO
ULTIMO_SERVER_ID_MAESTRO=VALOR_DEL_ULTIMO_SERVER-ID_MAESTRO_ESTABLECIDO
ULTIMO_SERVER_ID_ESCLAVO=VALOR_DEL_ULTIMO_SERVER-ID_ESCLAVO_ESTABLECIDO

     (*) En conf.dat no se pone el número de nodo, se termina con '_').
           Por ejemplo: HOST_MASTER=mysql_master_
     (**) Se recomienda no cambiar este valor, en caso de hacerlo, debe formatear los servicios previamente y luego modificar este nuevo valor en docker-compose.yml
             aunque utilice configurar_proyecto.sh este no actualiza el nuevo nombre en el docker-compose.yml (pero si en conf.dat).
``` 

> [!NOTE]  
> Todo estos problemas se puede ahorrar utilizando el script configurar_proyecto.sh.

Como todo el proyecto se sigue fuertemente la documentación, todo lo mencionado también está plasmado en el docker-compose.yml apenas se abre:
<!-- <p align="center"> <img src="./images/mensaje_inicial_docker_compose.png"  width="auto" height="auto"> </p> -->
<p align="center"> <img src="https://i.ibb.co/3mGCF62s/mensaje-inicial-docker-compose.png"  width="auto" height="auto"> </p>

[link imagen](https://i.ibb.co/3mGCF62s/mensaje-inicial-docker-compose.png)

#### **Lógica de nombres**
Se sigue una lógica de nombres en la definición de los servicios
  - 1. Contenedores: Existen dos definiciones de nombres utilizados: **mysql_proyecto_replicate_{tipo_nodo_mysql}_{valor_nodo}** y **mysql_proyecto_replicate_{otro_servicio}**  
        - **MySQL**:
          - **Maestros**: mysql_proyecto_replicate_master_{valor_nodo}
          - **Esclavos**: mysql_proyecto_replicate_slave_{valor_nodo}
          - **Router**: mysql_proyecto_replicate_router

        - **Capa de monitoreo**
          - **Prometheus**: mysql_proyecto_replicate_prometheus
          - **Grafana**: mysql_proyecto_replicate_grafana
          - **Cadvisor**: mysql_proyecto_replicate_cadvisor

  - 2. Host: 
        - **MySQL**:
          - **Maestros**: mysql_master_{numero_nodo} # NOTA: Siempre debe seguirle un guión bajo al tipo de nodo y el número de nodo asociado.
          - **Esclavos**: mysql_slave_{numero_nodo} # NOTA: Siempre debe seguirle un guión bajo  al tipo de nodo y el número de nodo asociado.
          - **Router**: mysql_router      
        - **Otros servicios**: el nombre del servicio, por ejemplo: "grafana", "cadvisor", etc

  - 3. Volumenes: 
        - **MySQL**: vol_mysql_{tipo_nodo}_{numero_nodo}
        - **Otros servicios**: {nombre_servicio}-data

## **Python**

### Abstracciones en Python   
En el proyecto se han implementado dos abstracciones clave en Python para gestionar y simplificar la interacción con los nodos de MySQL y la configuración de las topologías de replicación.     
Estas abstracciones son NodeMySQL y NodeManager y su objetivo principal es encapsular la complejidad de las operaciones de bases de datos, proporcionando una interfaz intuitiva y eficiente para trabajar con múltiples nodos en un entorno distribuido haciendo un enfoque hacia la escalabilidad, la mantenibilidad y la calidad del código.    
Se utilizan patrones de diseño para generarlas.   

> [!TIP]
> Los mismos se encuentran en /data/python/src/models.

Para modelar y utilizar estas abstracciones se posee un script de utilidades llamado utils ("./data/python/src/utils/utils.py") y Enums.py ("./data/python/src/models/Enums.py") que es un componente que define enumeraciones y constantes que se utilizan en todo el sistema para garantizar consistencia y claridad en el código. 

### **Enums**    
Enums.py contiene las siguientes enumeraciones:
- **NodeType**: Define los tipos de nodos disponibles en el sistema:
  - **MASTER**: Nodo maestro, capaz de realizar operaciones de escritura y replicación.
  - **SLAVE**: Nodo esclavo, que recibe datos replicados desde un nodo maestro.
  - **NORMAL**: Nodo sin un rol específico de replicación.

- **TopologyType**: Define las topologías de replicación soportadas:
  - **MASTER_SLAVE**: Replicación tradicional de un nodo maestro a uno o más nodos esclavos.
  - **MASTER_MASTER**: Dos nodos maestros que se replican entre sí.
  - **CIRCULAR**: Replicación en anillo entre múltiples nodos maestros.
  - **GROUP_SINGLE_PRIMARY**: Replicación en grupo en modo Single-Primary.
  - **GROUP_MULTI_PRIMARY**: Replicación en grupo en modo Multi-Primary.

- **DataSyncType**: Define los niveles de sincronización disponibles:
  - **ASYNC**: Replicación asíncrona, donde los datos se replican sin garantía de sincronización inmediata.
  - **SEMI_SYNC**: Replicación semi-síncrona, donde los datos se replican en al menos un nodo antes de confirmar la operación.
  - **SYNC**: Replicación síncrona (simulada), donde los datos se replican en todos los nodos antes de confirmar la operación.

### **Métodos De utilidades**
utils.py contiene las siguiente utilidades:

- **get_conf(ruta_conf, patrones)**:    
  Obtiene configuraciones del archivo conf.dat (o cualquier otro, de ser necesario).    
  Debe pasarse la ruta del archivo de configuración y una lista con los valores a buscar.  

  Por ejemplo:  
  ``` python
    from utils import get_conf
    config = get_conf('data/mysql/conf/conf.dat', ['MAX_MASTER', 'MAX_SLAVE'])
    max_master = config['MAX_MASTER'] # Se obtiene la cantidad de nodos maestros  para trabajar.
    max_slave = config['MAX_SLAVE'] # Se obtiene la cantidad de nodos  esclavos para trabajar.
  ```

- **obtener_ip_contenedor(nombre_contenedor)**: Obtiene la IP de un contenedor.  
  Por ejemplo:  
  ``` python
    from utils import obtener_ip_contenedor
    from models.NodeMySQL import NodeMySQL
    ip_maestro = obtener_ip_contenedor('mysql_proyecto_replicate_master_1')
    print(ip_maestro) # 192.168.96.2
    maestro_1 = NodeMySQL(...,host=ip_maestro)
  ```

### **NodeMySQL**  
La clase NodeMySQL abstrae un nodo de MySQL ya sea maestro, esclavo o normal (vanilla), encapsulando todas las operaciones relacionadas con la conexión, inserción, consulta, actualización y eliminación de datos.    
Su objetivo es simplificar la interacción con la base de datos, reduciendo la necesidad de escribir código repetitivo y manejando errores de manera centralizada.

Un nodo encapsula:
  - **nombre_servicio**: El nombre del nodo (en nuestro caso, el contenedor).
  - **host**: La IP del nodo.
  - **port**: El puerto del nodo.
  - **tipo_nodo**: El tipo de Nodo (MASTER, SLAVE ó NORMAL definida en la clase Enums.py).
  - **version**: La versión del nodo.
  - **enable**: Si esta en funcionamiento.
  - **connection**: Conexión a la base de datos.
  - **region**:  Región en la que se encontraría el nodo (útil por ejemplo en un caso de uso maestro-maestro para saber desde que nodo utilizar).

Contiene los siguientes métodos principales:
  - **conectar(force=False, print_msg=True)**: Establece la conexión con la base de datos. Si force=True, intenta conectarse incluso si el nodo no está habilitado.    
  - **desconectar(print_msg=True)**: Cierra la conexión con la base de datos.   
  - **insertar(tabla, data, print_msg=True)**: Inserta datos en una tabla específica.   
  - **consultar(query=None, tabla=None, condicion=None, print_msg=True)**: Realiza consultas a la base de datos. Si no se proporciona una query, se realiza una consulta completa a la tabla especificada.    
  - **actualizar(tabla, data, condicion, force=False, print_msg=True)**: Actualiza registros en una tabla según una condición.   
  - **eliminar(tabla, condicion, print_msg=True)**: Elimina registros de una tabla según una condición.   

### NodeManager
La clase NodeManager centraliza la gestión de múltiples nodos de MySQL, permitiendo la configuración y coordinación de las topologías de replicación.   
Su objetivo es simplificar la gestión de nodos, proporcionando métodos para agregar, eliminar, conectar y desconectar nodos, así como para realizar operaciones de replicación y pruebas de integración.
La clase utiliza el patrón Singleton para garantizar que solo exista una instancia de la clase en todo el sistema, centralizando la gestión de los nodos.    
También se puede decir que se utiliza un patrón Observer (aunque no se implementa explícitamente) ya que la clase actúa como un observador central que monitorea y gestiona el estado de los nodos.

Encapsula:  
  - **nodos**: Todos los nodos del cluster.  
  - **topologia**: La topología utilizada en los nodos.  
  - **direccion**: La direccionalidad de los nodos (Unidireccional o Bidireccional).  
  - **data_sync**: El nivel de sincronización utilizado.  
  - **_total_nodos**: Cantidad de nodos.  

Contiene los siguientes métodos principales:
  - **agregar_nodo(nodo:NodeMySQL, conectar=True, print_msg=True)**: Agrega un nodo al cluster Si conectar=True, establece la conexión automáticamente. print_msg (True) imprime los mensajes de información ya sea de éxito ó fallo.
  - **quitar_nodo(nodo)**: Elimina un nodo de la gestión y lo desconecta.
  - **conectar_todos_los_nodos(force=False, print_msg=False)**: Conecta todos los nodos gestionados.
  - **desconectar_todos_los_nodos(print_msg=False)**: Desconecta todos los nodos gestionados.
  - **insertar_registro_nodo_maestro(maestro, tabla, data, print_msg=True)**: Inserta un registro en un nodo maestro, en caso de no pasarse un nodo maestro (o de pasarse un nodo maestro que no esta activo) se busca uno.
  - **consulta_agg(nodo, query=None, clausura=None, tabla=None, condicion=None, agg='COUNT', print_msg=False)**: Realiza una consulta agregada en un nodo específico. También se puede utilizar para hacer consultas normales.
  - **obtener_maestros(), obtener_esclavos(), obtener_todos_los_nodos(exclude_normal=True)**: Devuelve listas de nodos según su tipo.

### **Tests**
Se han implementado pruebas unitarias para las clases NodeMySQL y NodeManager, así como pruebas de integración para cada una de las topologías de replicación.   
Estas pruebas aseguran que los nodos estén correctamente configurados, que los datos se repliquen de manera consistente y que el sistema sea robusto ante fallos.

Los mismos se encuentran:
- **data/python/src/models/tests** : Para testear los modelos NodeMySQL y NodeManager.
- **data/python/test_topologias** : Para testear las topología que se este ejecutando desde el script ejecutar_test.py.

#### **Pruebas para NodeMySQL**
- **Conexión y Desconexión**:
  - Verificar que un nodo se conecte y desconecte correctamente de la base de datos.
  - Asegurar que se manejen correctamente los errores de conexión (por ejemplo, credenciales incorrectas o servidor no disponible).

- **Operaciones CRUD**:
  - **Inserción**: Validar que los datos se inserten correctamente en una tabla.
  - **Consulta**: Verificar que las consultas devuelvan los datos esperados.
  - **Actualización**: Asegurar que los registros se actualicen según la condición proporcionada.
  - **Eliminación**: Comprobar que los registros se eliminen correctamente.

- **Validación de Datos**:
  - Verificar que los métodos manejen correctamente datos inválidos (por ejemplo, tablas inexistentes o diccionarios vacíos, etc).

#### **Pruebas para NodeManager**
  - **Gestión de Nodos**:
    - Validar que los nodos se agregan y eliminan correctamente.
    - Asegurar que los nodos se conecten y desconecten de manera adecuada.

  - **Operaciones de Replicación**:
    - Verificar que la inserción de datos en un nodo maestro se replique correctamente en los nodos esclavos.
    - Asegurar que las consultas devuelvan datos consistentes en todos los nodos.

  - **Pruebas de Consistencia**:
    - Comprobar que los datos sean consistentes entre los nodos después de operaciones de inserción, actualización y eliminación.

#### **Pruebas Para Las Topologías**
Para validar el correcto funcionamiento de cada topología de replicación, también se hacen test al finalizar una configuración del mismo (Siempre y cuando en conf.dat la propiedad TEST_SERVICES tenga el valor 1) asegurando de esta forma que los datos se repliquen de manera consistente y que los nodos estén siempre disponibles.

Se hace un testeo simple pero eficiente a la topología en cuestión:
- **Test de Estado en Línea**:
  - Verificar que todos los nodos estén online y disponibles.

- **Test de Consistencia de Datos**:
  - Insertar datos en los nodos maestros y validar que se repliquen en los esclavos.
  - Realizar consultas en todos los nodos para asegurar que los datos sean consistentes.

- **Test de Inserción de Datos**:
  - Insertar datos en cada nodo maestro/primario y comprobar que se repliquen correctamente en los demás nodos.
  - Insertar datos en los nodos esclavos/secundarios y que no se repliquen.

> [!NOTE]  
> En topologías bidireccionales (Maestro-Maestro, Circular, Multi-Primary), se verifica que la inserción en cualquier nodo se replique en los demás.

<!-- <p align="center">   <img src="./images/ejemplo_de_test_topologia_GR_MP_superados.png"  width="auto" height="auto"> </p> -->
<p align="center">   <img src="https://i.ibb.co/VpBfWNrk/ejemplo-de-test-topologia-GR-MP-superados.png"  width="auto" height="auto"> </p>

[link imagen](https://i.ibb.co/VpBfWNrk/ejemplo-de-test-topologia-GR-MP-superados.png)

### **Capa De Monitoreo**    
La capa de monitoreo del proyecto está compuesta por tres servicios clave: Prometheus, Grafana y Cadvisor.  
Cada uno cumple una función específica y, juntos, proporcionan una visibilidad completa del estado del sistema. 

- **Prometheus**:  
  Es un sistema de monitoreo y alerta de código abierto diseñado para recolectar y almacenar métricas en tiempo real.   
  Funciona a través de la recolección periódica (mediante un sistema de scraping) de métricas de los nodos de MySQL (en nuestro caso).   
  Ofrece alto rendimiento ya que puede manejar grandes volúmenes de datos en tiempo real, como también flexibilidad ya que permite definir métricas personalizadas y alertas.   
  Es fácilmente integrable con otros servicios, como nuestro caso de uso con grafana y cadvisor.

- **Grafana**:   
  Es una herramienta de visualización de datos de código abierto que permite crear paneles interactivos y dashboards.    
  El mismo tomará las métricas recolectadas por Prometheus y las presentará en paneles visuales fáciles de entender.    
  Su interfaz es intuitiva y tiene compatibilidad con múltiples fuentes de datos, también permite compartir dashboards con otros usuarios.    

- **Cadvisor**:  
  Cadvisor (Container Advisor) es una herramienta de monitoreo de contenedores desarrollada por Google.    
  Recolecta métricas de uso de recursos (CPU, memoria, red, etc.) de los contenedores Docker.    
  En nuestro caso podemos ver cada uno de estos datos para todos nuestros nodos.   
  Consume pocos recursos por lo que lo hace ideal para entornos con múltiples contenedores como en este caso.    
  Por último las métricas generadas son recolectadas por Prometheus y visualizadas en Grafana. 

> [!NOTE]  
> Inicialmente iba a utilizar PMM (Percona Monitoring and Management) para la capa de monitorización.    
> La misma debe instalarse en dos modos: El cliente y un servidor.  
> Cada cliente debe ir en cada contenedor de MySQL creado (o en su contrario, crear un contenedor para el mismo) y además debe instalarse un servidor en otro contenedor.    
> Esto haría que se aumente demasiado el consumo de recursos y la complejidad del sistema sin ser realmente necesario para nuestro caso de uso.    
> Por esta razón elegí utilizar Prometheus, Grafana y Cadvisor ya que se logra un monitoreo eficiente sin necesidad de instalar software adicional en cada nodo (o en caso de usar la versión en contenedores el tener que gestionar los servicios en el docker-compose.yml), reduciendo la carga de recursos y simplificando la gestión del sistema.

## **Ejecución y Configuración del proyecto**
Los scripts configurar_proyecto.sh y ejecutar_proyecto.sh son fundamentales para el proyecto.     
Son herramientas que resuelven los problemas más críticos: la gestión, automatización, escalabilidad y la validación del sistema.   
De esta manera se logra que el proyecto sea fácil de implementar, gestionar y escalar.

### **Estructura de mis scripts en BASH**
Para ordenar un poco para un tercero (y también para mi) utilizo la siguiente lógica al crear código en bash.
Dado que a diferencia de otros proyectos aquí hay más desarrollo en bash me parece apropiado explicar mi forma de desarrollar en el mismo.  

- **Argumentos y Opciones**  
  La línea seguida al shebang (aquel que define el intérprete a usar -bash en nuestro caso-) le sigue el nombre del script.  
  Abajo de este defino en un comentario de si recibe argumentos.   
  Este mismo proceso lo aplico también a cada función que creo.  
  Por ejemplo:  

  - Un solo argumento
    ``` bash
      #!/bin/bash
      # test.sh
      # ARG $NUMERO
    ``` 
  - Un solo argumento pero se especifica el valor esperado (guión especifica rango y pipe ( | ) especifica opciones posibles)
      ``` bash
        #!/bin/bash
        # test.sh
        # ARG $NUMERO[1-9]
      ``` 

  - Dos ó más argumentos y se explica que hace (alguno o todos).
    ``` bash
      #!/bin/bash
      # test.sh
      # ARGs $NOMBRE $APELLIDO $ES_MAYOR[0|1]
      # $ES_MAYOR permite un acceso total a la función test_2
    ``` 

  - Argumentos opcionales.
    ``` bash
      #!/bin/bash
      # test.sh
      # ARGs $ACCION $NOMBRE[OPTIONAL] 
      # Si se pasa $NOMBRE en cada acción se mencionará.
      ``` 
      Argumento OPCIONAL pero que tiene relación con alguno de los parámetros del script/función.  
      Ejemplo real (gestionar_backups.sh):  
      ``` bash
      #!/bin/bash
      # gestionar_backups.sh
      # ARGs $ACCION[crear|restaurar] $NOMBRE[OPTIONAL->$ACCION="restaurar"] 
      # Si $ACCION es "restaurar" y no se pasa un $NOMBRE entonces se asume que es "LAST"
    ``` 

- **Mencionar argumentos al usar funciones**   
  Siempre que llamo una función la primera vez (en el script ó en un bloque de código) a su derecha de forma comentada pongo los argumentos que pide esa función con sus nombres.   
  - Fragmento de código donde se sube un archivo a un contenedor:
    ``` bash
    #!/bin/bash
    # test.sh
    ... # Código 
    $DIR_BINS/subir_archivo.sh "$servicio" "$DIR_PROYECTO/data/mysql/conf/maestro-esclavo/slave/my.cnf" "/etc/my.cnf" "   =>" #ARGs $SERVICE $PATH_HOST $PATH_CONTAINER $STDOUT_PREFIX
    ``` 

- **Definición de secciones**  
  Por último en algunos casos defino de forma comentada una sección para separar las funcionalidades entre funciones o scope.   
    ``` bash
      #!/bin/bash
      # test.sh
      ###########################################################
      # Funciones de verificación                               #
      ###########################################################
      ... # Código 

      ###########################################################
      # Variables                                               #
      ###########################################################
      DIR_PROYECTO=
      DIR_BINS=
    ``` 

### **Configuración (configurar_proyecto.sh)**
Permite configurar y personalizar el proyecto de manera dinámica, adaptándose a diferentes necesidades y escenarios.    
Su principal función es gestionar el archivo docker-compose.yml y el archivo de configuración conf.dat, asegurando que el sistema esté listo para su ejecución.   
Como se mencionó anteriormente cada vez que se gestione el docker-compose.yml se generará una copia de seguridad en la carpeta /backups.    
Recomiendo que antes de iniciar alguna topología con ejecutar_proyecto.sh configure según a sus necesidades.

Las funciones que ofrece son:
- **Agregar o Eliminar Nodos**:  
  Permite agregar o eliminar nodos (maestros y esclavos) en docker-compose.yml junto con la gestión de la creación/eliminación de su volumen asociado, manteniendo la coherencia con conf.dat.   
  Asegura que los puertos y server-id se asignen correctamente, evitando conflictos.

- **Gestión de Copias de Seguridad**:  
  Crea copias de seguridad de docker-compose.yml antes de realizar cambios, permitiendo restaurar versiones anteriores en caso de errores.
    
- **Configuración de Propiedades**:  
  Modifica propiedades clave en conf.dat, como el número de nodos a iniciar (MAX_MASTER, MAX_SLAVE), el nivel de sincronización (ASYNC, SEMI_SYNC, SYNC), habilitar el testeo, cambiar el nombre de contenedor, host, establecer el uso de MySQL Router y de iniciar la capa de monitorización una vez configurado el modelo de replicación.

# **Interacción**
Puede ejecutarse mediante flags o de forma interactiva, lo que lo hace accesible tanto para usuarios avanzados como para aquellos con menos experiencia.  
Los flags son:  
  - Para interactuar con docker-compose.yml: 
    - --add-master [1-9] : **Agregar (N) nodo maestro**
    - --add-slave [1-9] : **Agregar (N) nodo esclavo**
    - --remove-master [1-9] : **Eliminar (N) nodo maestro**
    - --remove-slave [1-9] : **Eliminar (N) nodo esclavo**
    - --restore-docker-compose ["last"|"name"|"original"] : **Restaurar docker-compose.yml**  
      Donde: 
        - **"last"** restaura la última versión 
        - **"name"** según el nombre del fichero en /backups
        - **"original"** el docker-compose que viene por defecto.

  - Configurar conf.dat según necesidades:
    - --conf [opt]
          Donde opt:
      - --set-max-[master|slave] N : **Establecer cantidad de nodo a utilizar según el tipo**.
      - --set-sync [async|semi-sync|sync] : **Establece el nivel de sincronización**.
      - --set-test [0|1] : **Establece si debe realizarse el test cada vez que se inicia alguna topología**.
      - --set-services-name-[master|slave] "nombre" : **Establecer el nombre de servicio y contenedor** (DEBE SER IGUAL PARA TODOS EN docker-compose.yml).
      - --set-host-name-[master|slave] "host" : **Establecer el nombre de host**. (DEBE SER IGUAL PARA TODOS EN docker-compose.yml).
      - --set-timetout [10000-N] : **Establecer el tiempo de espera de sincronización de un nodo**
      - --set-replica-count [1-N] : **Establecer cuántos nodos deben sincronizarse**
      - --set-type-rep-group ['single'|'multi'] : **Establecer el modo para la replicación en grupo**
      - --set-use-mysql-router [0|1] : **Establecer el uso de MySQL Router para la replicación en grupo**
      - --set-start-monitoring-layer [0|1] : **Establecer si debe iniciarse la capa de monitorización cada vez que se inicia una topología.**

<!-- <p align="center"> <img src="./images/usage_configurar_proyecto.png"  width="auto" height="auto"> </p> -->
<p align="center"> <img src="https://i.ibb.co/pBjTsvrR/usage-configurar-proyecto.png"  width="auto" height="auto"> </p>
<p align="center"><em>Usage de configurar_proyecto.sh</em></p>

[link imagen](https://i.ibb.co/pBjTsvrR/usage-configurar-proyecto.png)

<!-- <p align="center"> <img src="./images/uso_interactivo_de_configurar_proyecto.png"  width="auto" height="auto"> </p> -->
<p align="center"> <img src="https://i.ibb.co/3yq3WMpB/uso-interactivo-de-configurar-proyecto.png"  width="auto" height="auto"> </p>
<p align="center"><em>Modo Interactivo - Insertando un nodo maestro (notar que dice MAX 6 ya que hay 3 nodos definidos en el docker-compose.yml)</em></p>

[link imagen](https://i.ibb.co/3yq3WMpB/uso-interactivo-de-configurar-proyecto.png)

### **Arquitectura de los archivos de configuración: conf.dat y bk.dat**
Hablé varias veces de estos archivos de configuración así que me parece importante mencionar como lo estructuro para el funcionamiento del proyecto.

#### **conf.dat**
En el caso de conf.dat lo primero que te encontrarás es un pequeño explicativo de lo hablado anteriormente.

<!-- <p align="center">   <img src="./images/mensaje_de_inicio_conf-dat.png"  width="auto" height="auto">  </p> -->
<p align="center">   <img src="https://i.ibb.co/fYhB0L75/mensaje-de-inicio-conf-dat.png"  width="auto" height="auto">  </p>

[link imagen](https://i.ibb.co/fYhB0L75/mensaje-de-inicio-conf-dat.png)

La estructura del mismo esta basadas en "secciones" con un formato de doble corchete.   
Las mismas contienen propiedades basadas en la sección, el formato de las propiedades deben seguir esta forma: \<PROPIEDAD\>=\<VALOR\>, es decir, debe ir todo junto, no puede haber comentarios ('#') después del valor asociado y tampoco espacios iniciales en el nombre de la \<PROPIEDAD\>.    
En caso que \<VALOR\> sea una cadena con espacios entre la misma debe ponerse entre comillas dobles.     
Algunas secciones contienen una única propiedad actualmente pero en caso de ser necesario se pueden agregar más.    
Las propiedades estan documentadas, generalmente se menciona el tipo de valor que aceptan y si necesitan seguir alguna lógica de diseño.  

Las secciones que se encuentran son:
- **[[BUILD]]** : Contiene propiedades relacionadas a la construcción de los servicios.
- **[[DIRS]]** : Contiene propiedades relacionadas a direcciones de carpeta.
- **[[SCRIPTS]]** :   
  Contiene propiedades relacionadas a scripts a utilizar durante la configuración de los modelos de replicación.      
  Quedó obsoleto luego de la implementación del modelo maestro-esclavo.     
  Para evitar problemas con ese modelo se mantuvo.   
- **[[CONF-REPLICATION]]** :    
  Contiene propiedades banderas que indican si se configuraron ciertas configuraciones en la implementación (como my.cnf en TODOS los nodos).
- **[[TOPOLOGÍA]]** :   
  Contiene propiedades que indican si se configuró completamente una topología.    
  De forma de cadena lo define TOP_TYPE pero si no son definidos por las propiedades REP_[M_E|M_M|C|GR] con valores 0 ó 1.
- **[[SYNCHRONIZATION]]** : Contiene propiedades relacionadas al nivel de sincronización.
- **[[TEST]]** : Contiene propiedades relacionadas a los test en python.
- **[[SERVICES-NAMES]]** : Contiene propiedades relacionadas a los nombre de los servicios en docker-compose.yml, necesarios para el funcionamiento de script ejecutar_proyecto.sh
- **[[HOST-NAMES]]** : Contiene propiedades relacionadas al nombre de host definidos en host de docker-compose.yml.
- **[[SERVICES-INFO]]** : Contiene propiedades de utilidad de inicio de servicios, como la cantidad de cada tipo al iniciarse una topología.
- **[[DB-INFO]]** : Contiene propiedades relacionadas a las bases de datos de MySQL.
- **[[MYSQL-ROUTER]]** : Contiene las propiedades relacionadas a MySQL Router.
- **[[MONITORING&OBSERVABILITY-LAYER]]** : Contiene las propiedades relacionadas a la capa de monitoreo.
- **[[CONF-DATA]]** : Contiene propiedades relacionadas para el uso del script configurar_proyecto.sh.  

Por ejemplo:   
<!-- <p align="center">   <img src="./images/secciones_iniciales_conf-dat.png"  width="auto" height="auto"> </p>   -->
<p align="center">   <img src="https://i.ibb.co/FqhWrTLC/secciones-iniciales-conf-dat.png"  width="auto" height="auto"> </p>  

[link imagen](https://i.ibb.co/FqhWrTLC/secciones-iniciales-conf-dat.png)

> [!NOTE]  
> Dado lo que se observa en esta imagen podemos asegurar que los servicios estan construidos (BUILD=1).     
> La topología utilizada es replicación en grupo en modo Multi-Primary (TOP_TYPE=GRM).     
> Los archivos my.cnf fueron configurados en cada nodo (CONF_MY_DB=1).   

  
<!-- <p align="center">  <img src="./images/ultima_seccion_conf-dat.png"  width="auto" height="auto"> </p> -->
<p align="center">  <img src="https://i.ibb.co/wZyhBpzm/ultima-seccion-conf-dat.png"  width="auto" height="auto"> </p>

[link imagen](https://i.ibb.co/wZyhBpzm/ultima-seccion-conf-dat.png)

#### **bk.dat**
En el caso de bk.dat te encontrarás inicialmente algo como esto:

<!-- <p align="center"> <img src="./images/estado_inicial_bk-dat.png"  width="auto" height="auto"> </p> -->
<p align="center"> <img src="https://i.ibb.co/BKH5359b/estado-inicial-bk-dat.png"  width="auto" height="auto"> </p>

[link imagen](https://i.ibb.co/BKH5359b/estado-inicial-bk-dat.png)

En este caso se puede decir que bk.dat "está vacío" ya que no contiene ningún dato ajeno a los valores originales (ya que veríamos una sección llamada LAST, que indica el último backup creado y otras secciones si hubiera más copias de seguridad).

Cuando interactues por primera vez con configurar_proyecto.sh (por ejemplo agregando dos nodos esclavos) obtendrás algo como esto:

<!-- <p align="center">   <img src="./images/estado_bk-dat_luego_de_primera_modificación.png"  width="auto" height="auto"> </p> -->
<p align="center">   <img src="https://i.ibb.co/gLTgR112/estado-bk-dat-luego-de-primera-modificaci-n.png"  width="auto" height="auto"> </p>

[link imagen](https://i.ibb.co/gLTgR112/estado-bk-dat-luego-de-primera-modificaci-n.png)

En este caso observamos que la nueva sección LAST que apareció, no es distinta al "ORIGINAL" ya que contiene los valores por defecto al escalar los esclavos en dos.
La única diferencia sería el nombre del archivo.   
El mismo se forma agregando la fecha de tiempo (AAAAMMDDHHMMSS) del momento en que se crea la copia.  
Observemos ahora que pasa si aumento en uno los maestros actuales.

<!-- <p align="center">   <img src="./images/mensaje_escalado_nodo_maestro.png"  width="auto" height="auto"> </p> -->
<p align="center">   <img src="https://i.ibb.co/NdCkzJXC/mensaje-escalado-nodo-maestro.png"  width="auto" height="auto"> </p>
<p align="center"><em>Mensajes de salida al ejecutar ./configurar_proyecto --add-master 1</em></p>  

[link imagen](https://i.ibb.co/NdCkzJXC/mensaje-escalado-nodo-maestro.png)

y ahora tendremos 4 nodos maestro y 5 nodos esclavos pero la nueva sección "LAST" de bk.dat contiene 3 nodos maestros (MASTER_CREADOS) y 5 nodos esclavos (SLAVES_CREADOS):
<!-- <p align="center">   <img src="./images/estado_bk-dat_luego_de_segunda_modificacion.png"  width="auto" height="auto"> </p> -->
<p align="center">   <img src="https://i.ibb.co/LDnNFRbm/estado-bk-dat-luego-de-segunda-modificacion.png"  width="auto" height="auto"> </p>

[link imagen](https://i.ibb.co/LDnNFRbm/estado-bk-dat-luego-de-segunda-modificacion.png)

Notar que:
  - El "LAST" anterior fue cambiado por el nombre del backup (docker-compose_20250227182751.yml) y fue "arrastrado" hacia abajo.
  - Las propiedades del ex-LAST cambiaron su nombre de "BK_LAST_..." a "BK_20250227182751_..."
  - El nuevo "LAST" (docker-compose_20250303020720.yml) contiene la información necesaria para restaurar el anterior conf.dat (5 esclavos, 3 maestros, server-id-maestro:5, etc).    
    Cada inserción sigue una lógica de pila, será insertado en la parte superior debajo de la leyenda "#### [INSERTAR NUEVOS BACKUP DESDE AQUI] ####".   

> [!IMPORTANT]    
> Este mensaje no puede ser modificado de ninguna manera ya que generaría que falle las inserciones de los nuevos backups.

Ahora si listamos la carpeta /backups podremos observar que tenemos 3 docker-compose.yml (uno que es el original, el anterior al actual LAST y el LAST):
<!-- <p align="center">   <img src="./images/listado_de_backups_luego_de_2_mod_a_docker_compose.png"  width="auto" height="auto"> </p> -->
<p align="center">   <img src="https://i.ibb.co/ksGsqbjZ/listado-de-backups-luego-de-2-mod-a-docker-compose.png"  width="auto" height="auto"> </p>

[link imagen](https://i.ibb.co/ksGsqbjZ/listado-de-backups-luego-de-2-mod-a-docker-compose.png)

Ahora si quisiera restaurar a mi versión con 5 esclavos y 3 maestros (docker-compose_20250303020720.yml) simplemente debo ejecutar:    
./configurar_proyecto.sh --restore-docker-compose "docker-compose_20250303020720.yml"

<!-- <p align="center">   <img src="./images/restaurando_docker_compose_por_nombre.png"  width="auto" height="auto"> </p> -->
<p align="center">   <img src="https://i.ibb.co/jvWFPSh9/restaurando-docker-compose-por-nombre.png"  width="auto" height="auto"> </p>

[link imagen](https://i.ibb.co/jvWFPSh9/restaurando-docker-compose-por-nombre.png)

y si observamos conf.dat:

<!-- <p align="center">   <img src="./images/conf-dat_luego_de_resturar.png"  width="auto" height="auto"> </p> -->
<p align="center">   <img src="https://i.ibb.co/35FdNKxx/conf-dat-luego-de-resturar.png"  width="auto" height="auto"> </p>

[link imagen](https://i.ibb.co/35FdNKxx/conf-dat-luego-de-resturar.png)

Donde podemos observar que se verifica con los valores contenidos en el último maestro y último esclavo en el docker-compose.yml:
<!-- <p align="center">   <img src="./images/valores_restaurados_del_docker-compose.png"  width="auto" height="auto"> </p> -->
<p align="center">   <img src="https://i.ibb.co/kbTzfJp/valores-restaurados-del-docker-compose.png"  width="auto" height="auto"> </p>
<p align="center"><em>Vemos que efectivamente existe 3 maestros y 5 esclavos y los valores asociados a puertos y server-id efectivamente son los mismos que los almacenados en conf.dat. Dado el tamaño del docker-compose tuve que recortar los 3 aportes.
</em></p>

[link imagen](https://i.ibb.co/kbTzfJp/valores-restaurados-del-docker-compose.png)

> [!NOTE]  
> Para futuros proyecto que tenga que tener un archivo de configuración pensaré en utilizar sqlite para crear, gestionar y utilizar las propiedades.     
> Basado en mi experiencia asumo que esto será suficiente y mas cómodo que la gestión actual.    
> En el proyecto "Infraestructura Big Data: Cluster Hadoop & Estrategías De Migración Multi-Herramienta" se utilizó la misma idea (de archivo de configuración) pero con menos propiedades que en este proyecto.    
> El problema radica que a medida que se escala se puede complejizar el obtener, utilizar y modificar estas propiedades, aunque una de las ventajas es el poder dejar comentario que describen las distintas propiedades y como modificarlas.
>    
> Aclaración: Si bien la mayoría de mis proyectos utilizan bash como gestor la diferencia radica en la cantidad de propiedades, generalmente son unas pocas y simplemente sirven de flag.   

### **Ejecución (ejecutar_proyecto.sh)**
El script ejecutar_proyecto.sh es el que se encarga de toda la implementación, el mismo ejecutará según sea pedido:  
- **conf_repl_master_slave.sh** : Configura la topología maestro-esclavo.
- **conf_repl_master_master.sh** : Configura la topología maestro-maestro y circular.
- **conf_repl_group.sh** : Configura el modelo avanzado de replicación en grupo según el tipo especificado (Single-Primary ó Multi-Primary). 

> [!NOTE]  
> La replicación en grupo por diseño utiliza un nodo con definición de maestro (en docker-compose) y el resto (de 2 a 8) esclavos.   
> Es importante para el caso que quiera crear escalar con mayor cantidad de nodos.

También dependiendo de la configuración establecida en conf.dat puede que se utilice:
- **conf_nivel_semi_sync.sh** : Que configura el nivel semi-sync y también el intento de sync.
- **verificar_replicacion_exitosa.sh**: Se encarga de obtener el binario de python para lanzar el script data/python/test_topologias/ejecutar_test.py. 

> [!TIP]   
> Recordar que se recomienda haber instalado un entorno virtual con la versión python 3.8 a 3.12 inclusive (comprobada en 3.10.12 y 3.12.3). 
> Haber instalado las dependencias necesarias (definidas en requirements.txt) y haber ejecutado ejecutar_proyecto.sh con el entorno virtual activado.   

Por último se arrancará la topología definida por el script necesario a cada tipo:
- **bootstrapping_replicacion_maestro_esclavo.sh**
- **bootstrapping_replicacion_maestro_maestro.sh** (válido también para circular/anillo)
- **bootstrapping_replicacion_por_grupo.sh**

Estos scripts mencionados están definidos en "./utils".    
Cada uno de estos script utiliza uno o varios scripts definidos en "./utils/bins".    
Esta modulación nace de evitar tanta sobrecarga de código en ejecutar_proyecto.sh y configurar_proyecto.sh.  

> [!NOTE]  
> Para dar un ejemplo intente no hacer lo mismo con configurar_proyectos.sh para que se vea (y sienta) lo impráctico que se hace en bash no realizar esta práctica, incluso si los scripts son lo bastante simple para replantearse si hacerlo en un script separado mi sensación es que vale la pena, desde el entendimiento del código mismo hasta para entender el flujo lógico.       
> La única contra es que dado el uso de conf.dat se debe en muchos casos estar obteniéndose los valores de las propiedades necesarias para cada caso.    
> Por otro lado, modularizar tanto los scripts puede ser contraproducente en ciertos casos, por ejemplo, debugging.    
> A veces se detecta un error pero no se puede detectar fácilmente de donde proviene.     

Los scripts realizados para el correcto funcionamiento de ejecutar_proyecto.sh son los siguientes (clasificados según su función):
- **Gestión**
  - **De Servicios**
    - **construir_servicios.sh**: Construye los servicios.
    - **destruir_servicios.sh**: Destruye los servicios y elimina los volúmenes si se pide. También se encarga de poner los valores por defectos en conf.dat.
    - **finalizar_servicios.sh**: Finaliza uno o varios servicios.
    - **iniciar_servicios.sh**: Iniciar una cantidad definida de servicios.
    - **iniciar_todos_los_servicios.sh**: Inicia todos los servicios.
    - **resetear_servicio.sh**: Resetear un servicio en específico.
    - **resetear_todos_los_servicios.sh**: Resetea todos los servicios.
  - **De Acciones En Contenedores**
    - **modificar_archivo_en_contenedor.sh**: Modifica un archivo plano a un contenedor.
    - **subir_archivo.sh**: Sube un archivo a un contenedor.
  - **Backups**
    - **gestionar_backup.sh**: Gestiona la creación y restauración de los backups.
- **Verificación y Validación**
  - **verificar_existencia_archivo.sh**: Verifica si un archivo existe.
  - **verificar_salida.sh**: Verifica la salida de algún proceso. Según el caso muestra un mensaje.
  - **verificar_servicio_online.sh**: Verifica si un servicio se encuentra Online.
  - **verificar_valor_no_nulo.sh**: Verifica que un valor no sea nulo.
- **Replicación y Base de Datos**
  - **gestionar_status_replica.sh**: Inicia la réplica según el tipo de modelo de replicación.
  - **obtener_datos_binlog.sh**: Obtiene los datos necesarios (file y position) del bin-log del nodo maestro.
  - **realizar_query_contenedor.sh**: Realiza una query a un nodo de MYSQL desde su shell.
- **Utilidades de Configuración**
  - **actualizar_propiedad_en_caso_exitoso.sh**: Actualiza una propiedad en el archivo de configuración si un stdout fue exitoso. 
  - **escribir_comentario.sh**: Escribe un comentario con cierto patrón.
  - **escribir_subtitulo.sh**: Escribe un comentario con un patrón mas chico que escribir_comentario.sh.
- **Ayuda y Uso**
  - **options.sh**: Muestra los mensajes de uso para modificar_proyecto.sh.
  - **usage.sh**: Mensaje de uso para ejecutar_proyecto.sh.
  - **usage_modificar_proyecto.sh**: Mensaje de uso para modificar_proyecto.sh.

> [!IMPORTANT]  
> Solo se menciona el objetivo de los scripts, la mayoría internamente se encarga de los errores o ciertos casos de usos necesarios del proyecto, verificaciones, etc.   
> La mayoría reciben argumentos que se encuentran documentados en el inicio del mismo.

#### **Uso del script**
Antes de iniciar el script, reitero nuevamente que, se debe haber creado un entorno virtual en data/python y haber instalado las dependencias de requirements.txt.   
Es crucial este paso si no quiere tener problemas al ejecutar los test de replicación (que por defecto está activado, puede desactivarlo con configurar_proyecto.sh --conf --set-test 0).    
Si no, se lanzará una excepción de que no se encuentra las librerías necesarias (docker y mysql-connection).    
En caso que no instales un entorno virtual y quieras utilizar tu versión de python ten en cuenta que si utilizas las dependencias necesarias en otros proyectos, scripts, etc, estos puedan no quedar funcionales por el cambio de versión.

> [!NOTE]  
> Importante haber dado permisos de ejecución a los scripts de la raíz del proyecto y a todos los scripts de la carpeta /utils y su carpeta hija bins.

El script utiliza getopts para gestionar los argumentos:
- -B : Construye todos los servicios. Debe hacerse la primera vez.
  ``` bash
    $ ./ejecutar_proyecto.sh -B # Se construye los servicios.
  ``` 
- -d : Detiene y remueve todos los contenedores. No elimina Volúmenes.
  ``` bash
    $ ./ejecutar_proyecto.sh -d
  ``` 
- -D : Detiene y remueve todos los contenedores. Elimina los volúmenes.
  ``` bash
    $ ./ejecutar_proyecto.sh -D # Apaga los servicios y los elimina junto a sus volúmenes asociados
  ``` 
- -S : Detiene todos los contenedores. No elimina ningún dato.
  ``` bash
    $ ./ejecutar_proyecto.sh -S
  ``` 
- -A : Inicia todos los servicios MySQL (definidos por MAX_MASTER y MAX_SLAVE) pero sin ninguna configuración.
  ``` bash
    $ ./ejecutar_proyecto.sh -a
  ``` 
- -m : Inicia replicación maestro-esclavo.
  ``` bash
    $ ./ejecutar_proyecto.sh -m # Configura e inicia la topología maestro-esclavo.
  ``` 
- -M : Inicia replicación maestro-maestro [2 nodos].
  ``` bash
    $ ./ejecutar_proyecto.sh -M
  ``` 
- -c : Inicia replicación circular [Multimaestro > 2 nodos].
  ``` bash
    $ ./ejecutar_proyecto.sh -c
  ``` 
- -g : Inicia replicación en grupo.
  ``` bash
    $ ./ejecutar_proyecto.sh -g # Configura e inicia la topología en grupo single-primary (por defecto) 
  ``` 
- -l : Iniciar la capa de monitoreo [Prometheus+Grafana+Cadvisor].
  ``` bash
    $ ./ejecutar_proyecto.sh -l
  ``` 
- -L : Detener la capa de monitoreo.
  ``` bash
    $ ./ejecutar_proyecto.sh -L
  ``` 
- -h : Abre el modo de uso.
  ``` bash
    $ ./ejecutar_proyecto.sh -h
  ``` 

Por ejemplo, podemos realizar lo siguiente para probar la topología maestr-esclavo y la replicación en grupo en modo primario:
``` bash
  $ ./ejecutar_proyecto.sh -B # Se construye los servicios.
  $ ./ejecutar_proyecto.sh -m # Configura e inicia la topología maestro-esclavo.
  $ ./ejecutar_proyecto.sh -D # Se desinstala, es necesario para aplicar las nuevas configuraciones.
  $ ./ejecutar_proyecto.sh -B # Se construye nuevamente los servicios.
  # Aplicamos configuraciones como el modo Multi-Primary, sin MySQL Router (por ende sin cluster InnoDB) y sin la capa de monitoreo
  $ ./configurar_proyecto.sh --conf --set-type-rep-group "multi" --set-use-mysql-router 0 --set-start-monitoring-layer 0
  $ ./ejecutar_proyecto.sh -g # Configura e inicia la topología en grupo Multi-Primary
``` 
> [!NOTE]  
> Puede utilizar '&&' para concatenar por ejemplo:    
>  ./configurar_proyecto.sh <opt_1> <opt_n> --conf <opt_conf_1> <opt_conf_2> <opt_conf_n> && ./ejecutar_proyecto.sh -B && ./ejecutar-proyecto -m

### **Flujo del script**
A continuación se explica la implementación de cada modelo de replicación a través del script ejecutar_proyecto.

> [!IMPORTANT]    
> (1)    
> - $DIR_UTILS hace referencia a la carpeta "./utils"     
> - $DIR_BINS hace referencia la carpeta "./utils/bins"     
>
> (2)    
> Dado que MySQL es muy susceptible a fallar dado cualquier cambio realizado mientras no este 100% funcional he decidido poner un tiempo de espera largo.   
> Una vez iniciado todos los nodos, al momento de configurar cada topología se esperará 180 segundos.    
> Por ejemplo, usando un SSD con unos 30 segundos era suficiente pero usando un HDD con 5400rpm 180 son suficiente (con el resto del hardware igual).     
> En caso de obtener un error al momento de configuración de las topologías como:    
> ERROR 2002 (HY000): Can't connect to local MySQL server through socket '/var/run/mysqld/mysqld.sock' (2)      
> Deberá aumentar mas el tiempo de espera.     

#### **Maestro-Esclavo** (./ejecutar_proyecto.sh -m)
- A) Se inician todos los nodos necesarios ($DIR_BINS/iniciar_servicios.sh):
  - 1 nodo maestro
  - N nodos esclavos  

<!-- <p align="center"> <img src="./images/paso_1_implementacio_maestro_esclavo.png"  width="auto" height="auto">  </p> -->
<p align="center"> <img src="https://i.ibb.co/k60b8LTv/paso-1-implementacio-maestro-esclavo.png"  width="auto" height="auto">  </p>

[link imagen](https://i.ibb.co/k60b8LTv/paso-1-implementacio-maestro-esclavo.png)

> [!TIP]   
> Para nuestro caso utilizaremos 3 nodos esclavos.

- B) Se comprueba si los servicios ya fueron configurados para esta topología (Esto se determina bajo el flag REP_M_E=1 en conf.dat).     
    En caso afirmativo inicia el script ($DIR_UTILS/conf_repl_master_slave.sh).  
    Sigue el siguiente flujo:
    - Se crea el usuario encargado de la replicación (en caso que no se haya realizado en otra ocasión).  
      Se actualiza la propiedad CONF_REP_USER=1 en conf.dat   

    - Se configura los nodos esclavos (Si no fue realizado anteriormente).  
      Se carga el correspondiente my.cnf. Si todos los esclavos se actualizan con exito se actualiza la propiedad CONF_MY_DB=1 en conf.dat.   
      <!-- <p align="center"> <img src="./images/paso_2_configuracion_implementacion_maestro_esclavo.png"  width="auto" height="auto">     </p> -->
      [link imagen](https://i.ibb.co/g8RJWcc/paso-2-configuracion-implementacion-maestro-esclavo.png)
      <p align="center"> <img src="https://i.ibb.co/g8RJWcc/paso-2-configuracion-implementacion-maestro-esclavo.png"  width="auto" height="auto">     </p>

    - Se obtienen los valores necesarios del bin-log del nodo maestro.  
      Se llama al script "$DIR_BINS/obtener_datos_binlog.sh", el mismo obtiene el nombre del bin-log y la posición en la cual empezar a replicar.  
      Luego se actualizan los parámetros de replicación en cada esclavo y se aplican.   
      [link imagen](https://i.ibb.co/tPNrvsZT/paso-3-configuracion-datos-bin-log.png)  
      <!-- <p align="center"> <img src="./images/paso_3_configuracion_datos_bin_log.png"  width="auto" height="auto"> </p> -->
      <p align="center"> <img src="https://i.ibb.co/tPNrvsZT/paso-3-configuracion-datos-bin-log.png"  width="auto" height="auto"> </p>

> [!NOTE]    
> Como notará, en caso de falla al momento de configurarse se deja constancia de aquellos paso ya realizados en la previa a completarse.   
> Gracias a esto, al volverse a iniciar no se vuelven a realizar aquellas configuraciones exitosas.  

- C) Se arranca los nodos esclavos. ($DIR_UTILS/bootstrapping_replicacion_maestro_esclavo.sh)
    <!-- <p align="center"> <img src="./images/paso_4_arranque_implementacion_maestro_esclavo.png"  width="auto" height="auto"> </p> -->
    [link imagen](https://i.ibb.co/VcVGPbnH/paso-4-arranque-implementacion-maestro-esclavo.png)
    <p align="center"> <img src="https://i.ibb.co/VcVGPbnH/paso-4-arranque-implementacion-maestro-esclavo.png"  width="auto" height="auto"> </p>
    

- D) Se determina el nivel de sincronización (Se determina bajo la propiedad TYPE_SYNC, por defecto es 'async' pero puede ser 'semi-sync' y 'sync').     
    En caso afirmativo se llama al script "$DIR_UTILS/conf_nivel_semi_sync.sh".  
    El mismo se encarga de instalar el plugin necesario y de configurar las propiedades determinadas para el tipo de replicación.    
    Una vez finalizado, configura la propiedad CONF_SYNC=1 en conf.dat.   
    Se vuelve a generar el bootstrapping.

    <!-- <p align="center"> <img src="./images/paso_configuracion_semi-sync_maestro_esclavo.png"  width="auto" height="auto"> </p> -->
    [link imagen](https://i.ibb.co/fdVHkXy1/paso-configuracion-semi-sync-maestro-esclavo.png)
    <p align="center"> <img src="https://i.ibb.co/fdVHkXy1/paso-configuracion-semi-sync-maestro-esclavo.png"  width="auto" height="auto"> </p>

> [!IMPORTANT]     
> Recuerde que el nivel sync no es válido para la versión oficial de MySQL, si bien se configura, no es funcional.   
> Por ende, se utiliza el mismo script que el semi-sync solo que aplica otros valores.   


- E) Se verifica si las tablas de la base de datos fueron creadas y cargadas.
    En caso negativo se realiza las acciones pertinentes, caso afirmativo se salta el paso.     
    <!-- <p align="center"> <img src="./images/paso_5_creacion_ablas_e_insercion_datos.png"  width="auto" height="auto"> </p> -->
    [link imagen](https://i.ibb.co/wF5P2X7j/paso-5-creacion-ablas-e-insercion-datos.png)
    <p align="center"> <img src="https://i.ibb.co/wF5P2X7j/paso-5-creacion-ablas-e-insercion-datos.png"  width="auto" height="auto"> </p>

> [!TIP]   
> Esto se determina bajo los flags DB_CREATE_TABLES=0 y DB_LOAD_DATA=0.  
> En caso de haberse realizado se cambia los estados a 1.

- F) Se verifica si se determinó iniciar la capa de monitoreo.    
    <!-- <p align="center"> <img src="./images/paso_inicio_capa_monitorizacion.png"  width="auto" height="auto"> </p> -->
    [link imagen](https://i.ibb.co/x8L9f674/paso-inicio-capa-monitorizacion.png)
    <p align="center"> <img src="https://i.ibb.co/x8L9f674/paso-inicio-capa-monitorizacion.png"  width="auto" height="auto"> </p>

> [!TIP]    
> Se determina bajo el flag AUTOMATICALLY_START_MONITORING_LAYER=1.    


- G) Se verifica si deben iniciarse los TEST.   
<!-- <p align="center"> <img src="./images/paso_6_test_implementacion_maestro_esclavo.png"  width="auto" height="auto"> </p> -->
[link imagen](https://i.ibb.co/G3V0hDvM/paso-6-test-implementacion-maestro-esclavo.png)
<p align="center"> <img src="https://i.ibb.co/G3V0hDvM/paso-6-test-implementacion-maestro-esclavo.png"  width="auto" height="auto"> </p>

> [!TIP]   
> Se determina a través del flag TEST_SERVICES=1.   

- H) Se muestra el mensaje final alcanzado.   
     Un mensaje de éxito indica que todo fue realizado correctamente, en caso de falla (en cualquier punto) se deja constancia del tipo de error y se frenan los servicios.  
    Ejemplo de cómo se evitan las configuraciones ya realizadas si se frena el proyecto (./ejecutar_proyecto.sh -S) y se vuelve a iniciar el modo maestro-esclavo.  
    <!-- <p align="center"> <img src="./images/ejemplo_implementacion_ya_realizada_previamente_maestro_esclavo.png"  width="auto" height="auto"> </p> -->
    [link imagen](https://i.ibb.co/tTqVrzbK/ejemplo-implementacion-ya-realizada-previamente-maestro-esclavo.png)
    <p align="center"> <img src="https://i.ibb.co/tTqVrzbK/ejemplo-implementacion-ya-realizada-previamente-maestro-esclavo.png"  width="auto" height="auto"> </

#### **Maestro-Maestro** (./ejecutar_proyecto -M)
- A) Primero comprueba que por lo menos haya 2 maestros construidos.

- B) Inicia los servicios.
  <!-- <p align="center"> <img src="./images/paso_1_implementacion_maestro_maestro.png"  width="auto" height="auto"> </p> -->
  [link imagen](https://i.ibb.co/ks3d9JmS/paso-1-implementacion-maestro-maestro.png)
  <p align="center"> <img src="https://i.ibb.co/ks3d9JmS/paso-1-implementacion-maestro-maestro.png"  width="auto" height="auto"> </p>

- C) Se verifica si se realizó previamente la configuración de este modelo de replicación (Se determina a través del flag REP_M_M=1).      
    En caso negativo se llama al script $DIR_UTILS/conf_repl_master_master.sh.    
    El mismo realiza lo siguiente:    
    - Verifica que exista el my.cnf necesario para este modelo en la carpeta /data/conf/maestro-maestro/
    - Se configura en cada nodo las propiedades auto_increment_increment y auto_increment_offset con los valores correspondientes. 
    - Se configuran  los parámetros de replicación. Se encarga de que se cumpla la bidireccionalidad.  
    Recordar que ahora se utiliza el método de replicación por GTID y no por binlog tradicional, además que se definen los canales de replicación para cada nodo.
    - Se reinicia todos los nodos. Se espera 30 segundos antes de proseguir.  
    - Se crea el usuario encargado de la replicación (en caso que no se haya realizado en otra ocasión).  
    - Se aplican los parámetros de configuración.

    Se deja constancia de que se configuró (REP_M_M=1)
    <!-- <p align="center"> <img src="./images/paso_2_configuracion_implementacion_maestro_maestro.png"  width="auto" height="auto"> </p> -->
    [link imagen](https://i.ibb.co/Tq2MTvm5/paso-2-configuracion-implementacion-maestro-maestro.png)
    <p align="center"> <img src="https://i.ibb.co/Tq2MTvm5/paso-2-configuracion-implementacion-maestro-maestro.png"  width="auto" height="auto"> </p>

- D) Se inicia el bootstrapping ($DIR_UTILS/bootstrapping_replicacion_maestro_maestro.sh)
  <!-- <p align="center"> <img src="./images/paso_3_arranque_implementacion_maestro_maestro.png"  width="auto" height="auto"> </p> -->
  [link imagen](https://i.ibb.co/jv89sqHM/paso-3-arranque-implementacion-maestro-maestro.png)
  <p align="center"> <img src="https://i.ibb.co/jv89sqHM/paso-3-arranque-implementacion-maestro-maestro.png"  width="auto" height="auto"> </p>

- E) Se configura el nivel de sincronización semi-sync o sync si fue solicitado.

- F) Se crean las tablas roles y usuarios. Se insertan los datos de inicio.

- G) Se inicia la capa de monitoreo si fue solicitado.

- H) Se inicia los TEST para la topología maestro-maestro.
  <!-- <p align="center"> <img src="./images/paso_6_test_implementacion_maestro_maestro.png"  width="auto" height="auto"> </p> -->
  [link imagen](https://i.ibb.co/mrFGk7f0/paso-6-test-implementacion-maestro-maestro.png)
  <p align="center"> <img src="https://i.ibb.co/mrFGk7f0/paso-6-test-implementacion-maestro-maestro.png"  width="auto" height="auto"> </p>
  <p align="center"><em>Aunque sean dos test también se verifica que todos los nodos puedan insertar en los otros datos y que todos los nodos vean estas actualizaciones.</em></p>

- F) Se muestra un mensaje de éxito o de fallo.

#### **Circular** (./ejecutar_proyecto -c)   
El modelo Circular se implementa igual que el modelo maestro-maestro, la única diferencia es que se verifica que haya más de dos nodos y las configuraciones se hacen para la cantidad que exista, a diferencia de maestro-maestro que son 2.   

Por ejemplo:   
- Configuración del modelo:   
  <!-- <p align="center"> <img src="./images/paso_2_configuracion_implementacion_circular.png"  width="auto" height="auto"> </p> -->
  [link imagen](https://i.ibb.co/1YChyzGj/paso-2-configuracion-implementacion-circular.png)
  <p align="center"> <img src="https://i.ibb.co/1YChyzGj/paso-2-configuracion-implementacion-circular.png"  width="auto" height="auto"> </p>

- Arranque de los nodo, creación de tablas e inserción   
  <!-- <p align="center"> <img src="./images/paso_arranque_y_creacion_tablas_y_insercion_modelo_circular.png"  width="auto" height="auto"> </p> -->
  [link imagen](https://i.ibb.co/PZ95mLW7/paso-arranque-y-creacion-tablas-y-insercion-modelo-circular.png)
  <p align="center"> <img src="https://i.ibb.co/PZ95mLW7/paso-arranque-y-creacion-tablas-y-insercion-modelo-circular.png"  width="auto" height="auto"> </p>

- Test    
  <!-- <p align="center"> <img src="./images/paso_6_test_implementacion_circular.png"  width="auto" height="auto"> </p> -->
  [link imagen](https://i.ibb.co/B2q8VScn/paso-6-test-implementacion-circular.png)
  <p align="center"> <img src="https://i.ibb.co/B2q8VScn/paso-6-test-implementacion-circular.png"  width="auto" height="auto"> </p>

#### **Replicación en grupo** (./ejecutar_proyecto -g)   
Como se mencionó en otras oportunidades, el diseño de ejecución para este modelo es el siguiente:
- 1 Nodo Maestro
- 2-8 Nodos Esclavos

> [!IMPORTANT]     
> Por defecto el modo de inicio es Single-Primary, si desea ejecutar el modo Multi-Primary modifique conf.dat utilizando configurar_proyecto.sh:     
> ./configurar_proyecto.sh --conf --set-type-rep-group "multi", luego ejecute ./ejecutar_proyecto -g.  

##### **Single-Primary**
- A) Se inicia el proceso:   
  - Se verifica si hay por lo menos tres nodo.    
    - Caso negativo, genera un error.     
    - Caso afirmativo, sigue el flujo.   

- B) Se verifica si se realizó previamente la configuración de este modelo de replicación (Se determina a través del flag REP_GR=1).     
  En caso negativo se llama al script "$DIR_UTILS/conf_repl_group.sh".  
  El mismo realiza lo siguiente:
  - Se carga a cada nodo el my.cnf que se encuentra en "data/mysql/conf/cluster".
  - Se cargan los scripts necesarios para este modelo a la carpeta "/scripts/sql" del contenedor.    
    Los scripts a cargar son para el bootstrapping, la creación del usuario replicador y el encargado de aplicar los parámetros de replicación.

  - Se configura el valor de cada nodo en la propiedad "group_replication_local_address"
    - En caso de utilizar mas de 3 nodos se acomoda el valor de la propiedad "group_replication_group_seeds" agregando la cantidad establecida.       
      En caso de ser tres simplemente se usa la definida en my.cnf.    

  - Se reinicia todos los nodos     
    <!-- <p align="center"> <img src="./images/paso_2_configuracion_implementacion_en_grupo_s.png"  width="auto" height="auto"> </p>    -->
    [link imagen](https://i.ibb.co/0pcYQZNY/paso-2-configuracion-implementacion-en-grupo-s.png" )
    <p align="center"> <img src="https://i.ibb.co/0pcYQZNY/paso-2-configuracion-implementacion-en-grupo-s.png"  width="auto" height="auto"> </p>   

  - Se crea el usuario replicador y MySQL Router para cada nodo
    <!-- <p align="center"> <img src="./images/paso_2_configuracion_implementacion_en_grupo_s_2.png"  width="auto" height="auto"> </p> -->
    [link imagen](https://i.ibb.co/kgbX5jFD/paso-2-configuracion-implementacion-en-grupo-s-2.png)
    <p align="center"> <img src="https://i.ibb.co/kgbX5jFD/paso-2-configuracion-implementacion-en-grupo-s-2.png"  width="auto" height="auto"> </p>

      - Se establece las propiedades banderas en conf.dat

- Bootstrapping
  <!-- <p align="center">  <img src="./images/paso_arranque_grp_single.png"  width="auto" height="auto"> </p> -->
  [link imagen](https://i.ibb.co/spZb2x74/paso-arranque-grp-single.png)
  <p align="center">  <img src="https://i.ibb.co/spZb2x74/paso-arranque-grp-single.png"  width="auto" height="auto"> </p>

- Se Verifica si existen las tablas y si contienen datos, caso contrario se realiza el o los pasos necesarios.

- Se verifica si se estableció el uso del Cluster Inno DB.     
  En caso afirmativo, se crea el cluster inno DB y se inicia MySQL Router.     
  Se determina a través de la propiedad USE_MYSQL_ROUTER=1.     

  <!-- <p align="center">  <img src="./images/paso_InnoDB_Cluster.png"  width="auto" height="auto"></p> -->
  [link imagen](https://i.ibb.co/C3TgW7LQ/paso-Inno-DB-Cluster.png)
  <p align="center">  <img src="https://i.ibb.co/C3TgW7LQ/paso-Inno-DB-Cluster.png"  width="auto" height="auto"></p>

- Se verifica si se debe iniciar la capa de monitoreo.
- Se verifica si se solicitó la ejecución de los test.
  <!-- <p align="center">  <img src="./images/paso_6_test_implementacion_gr_single.png"  width="auto" height="auto"> </p> -->
  [link imagen](https://i.ibb.co/yn0Kyhmw/paso-6-test-implementacion-gr-single.png)
  <p align="center">  <img src="https://i.ibb.co/yn0Kyhmw/paso-6-test-implementacion-gr-single.png"  width="auto" height="auto"> </p>

##### **Multi-Primary**  
El proceso es casi idéntico al modo Single-Primary a excepción al momento de configurar el archivo de configuración de MySQL que se agrega un paso adicional donde se habilita el modo Multi-Primary:  
- group_replication_single_primary_mode=OFF
- group_replication_enforce_update_everywhere_checks=ON

Luego se puede observar cambios en los apartados:  
- Configuración 
  <!-- <p align="center">  <img src="./images/paso_2_configuracion_implementacion_en_grupo_m.png"  width="auto" height="auto"> </p> -->
  [link imagen](https://i.ibb.co/bMZ8bbXt/paso-2-configuracion-implementacion-en-grupo-m.png)
  <p align="center">  <img src="https://i.ibb.co/bMZ8bbXt/paso-2-configuracion-implementacion-en-grupo-m.png"  width="auto" height="auto"> </p>

- Bootstrapping modo Multi-Primary  
  <!-- <p align="center">  <img src="./images/paso_arranque_grp_multi.png"  width="auto" height="auto"> </p> -->
  [link imagen](https://i.ibb.co/DPxbc47N/paso-arranque-grp-multi.png)
  <p align="center">  <img src="https://i.ibb.co/DPxbc47N/paso-arranque-grp-multi.png"  width="auto" height="auto"> </p>

- Test  
  <!-- <p align="center"> <img src="./images/paso_6_test_implementacion_gr_multi.png"  width="auto" height="auto"> </p> -->
  [link imagen](https://i.ibb.co/TDksbCb4/paso-6-test-implementacion-gr-multi.png)
  <p align="center"> <img src="https://i.ibb.co/TDksbCb4/paso-6-test-implementacion-gr-multi.png"  width="auto" height="auto"> </p>

- Creación del InnoDB Cluster  
  <!-- <p align="center"> <img src="./images/paso_InnoDB_Cluster_grp.png"  width="auto" height="auto"> </p> -->
  [link imagen](https://i.ibb.co/yFXPw9Bq/paso-Inno-DB-Cluster-grp.png)
  <p align="center"> <img src="https://i.ibb.co/yFXPw9Bq/paso-Inno-DB-Cluster-grp.png"  width="auto" height="auto"> </p>


## Instrucciones de Instalación
Las instrucciones para ejecutar el proyecto son sencillas:
- Clone el proyecto en cualquier directorio.

> [!TIP]    
> Recomiendo siempre descargar el proyecto en /home y cambiar el nombre del proyecto por uno sin espacio y más corto.      
> Por ejemplo, puede usar: mv $DIR_PROYECTO_CLONADO /home/proyecto_matias_alvarez_replicacion      
> El gestor fue realizado para poder manejar cualquier ruta pero haciendo pruebas hay casos en algunos sistemas que funciona bien y en otros no.       
> Para evitar problemas le recomiendo realizar esta acción.    

- Ingrese al directorio donde descargo el proyecto.
  ``` bash
    $ cd $DIR_TU_DIRECTORIO
  ``` 

- De permisos de ejecución a la carpeta /utils y /utils/bins.   
  Puede hacerlo con cualquiera de estas dos opciones:
  ``` bash
    (1) $ chmod -R +x utils # Más directo
    (2) $ chmod +x utils && chmod +x utils/bins 
  ``` 

- Cree un entorno virtual en /data/python/ llamado venv
  ``` bash
    $ cd data/python
    $ python|python --version # Debe estar en el rango [3.8;3.12]
    $ python|python3 -m venv venv (dependiendo que binario pueda usar puede ser python o python3 -o python<versión>)
  ``` 

- Inicie el entorno virtual
  ``` bash
    $ source venv/bin/activate
    # Ahora verá en su terminal al lado de su nombre
    (venv) nombre_usuario@dominio:$DIR_TU_DIRECTORIO/data/python
    # Esto indica que inicio correctamente el entorno virtual.
    # Si desea salir del entorno virtual ejecute en la terminal: deactivate
  ``` 

- Instale las dependencias (recuerde que debe estar en /data/python)
  ``` bash
    $ pip install -r requirements.txt
  ``` 

- Configure si necesita el proyecto con configurar_proyecto.sh
  ``` bash
    $ cd $DIR_TU_DIRECTORIO
    $ ./configurar_proyecto.sh --add-slave 1 --set-max-slave 4 --conf --set-start-monitoring-layer 1 
  ``` 

- Ejecute el proyecto con alguna de las topologías de su interés.
  ``` bash
    $ cd $DIR_TU_DIRECTORIO
    $ ./ejecutar_proyecto.sh -B && ./ejecutar_proyecto -m
  ``` 
  Si desea cambiar de topología formatee el proyecto:
  ``` bash
   $ cd $DIR_TU_DIRECTORIO
   $ ./ejecutar_proyecto.sh -D && ./ejecutar_proyecto -B && ./ejecutar_proyecto -M
  ``` 

Siéntase libre de testear todo lo que quiera y si tiene ganas y tiempo puede leer todos los script y desarrollos realizados, en los mismos encontrará comentarios de utilidad como explicaciones o decisiones de diseños.

## **Sistema utilizado para el proyecto**
El proyecto fue probado en:
- Windows 10 a través de WSL 2 (Ubuntu 22.04.3 LTS (GNU/Linux 5.15.167.4-microsoft-standard-WSL2 x86_64)).     
- Ubuntu 24.04.2 LTS

> [!NOTE]    
> A diferencia de otros proyectos no fue probado en una maquina virtual.   

El hardware utilizado es el siguiente:
  - Memoria RAM: 32 GB DDR4 2400mhz
  - CPU: i5 7400
  - Disco:
    - Windows 10: SSD 250GB 
    - Ubuntu: HDD 500gb 5400rpm

> [!TIP]    
> Con características similares a las propuestas será capaz de ejecutar todos los servicios con la máxima cantidad de nodos MySQL permitidos.   
> No hace falta 32GB de ram para lograrlo, posiblemente con 8 sea capaz para realizar pruebas con la cantidad máxima.     

## **Conclusión**  
A lo largo del proyecto aprendimos que es la replicación de datos en bases de datos, sus fundamentos y todas las características que la envuelve.   
Estas son las topología (como los nodos están conectados y cómo se distribuyen los datos entre los mismos), la direccionalidad (en qué dirección fluyen esos datos), su alcance (toda la base de datos, ciertas tablas, etc), el nivel de sincronización (cuantos nodos quiero que se actualicen antes de poder consultar los datos), entre otros.     
Vimos cómo cada modelo tiene sus ventajas y desventajas y cómo tienen como objetivo común mejorar la disponibilidad, redundancia y escalabilidad en entornos distribuidos.   

Cuando hablamos de los distintos modelo aprendimos que:   
La topología maestro-esclavo está caracterizada por tener un único maestro y uno o más nodos esclavos que replican la información garantizando alta disponibilidad, reducción de carga en el servidor principal (ya que en vez de consultar los datos en el maestro se consulta en alguno de los esclavos) y escalado de datos.   
Los problemas con los que nos encontramos es que solo hay un nodo escribiendo datos, generando que no pueda escalar las escrituras y dependiendo del nivel de sincronización elegido es probable que tenga una consistencia eventual.   
Su configuración es bastante sencilla, simplemente se sigue los pasos comunes (con las necesidades de este modelo) de creación del usuario encargado de la replicación, configuración de my.cnf y de configuración de los parámetros de replicación según el método de replicación utilizado.    

El modelo maestro-maestro es otra historia, cada nodo es tanto maestro como esclavo al mismo tiempo, permitiendo que cada nodo tenga su propio conjunto de datos.      
De esta forma se puede escribir datos y recibir datos de otro maestro sin problemas.       
Se utiliza este modelo cuando se opera en ubicaciones geográficas mejorando así el rendimiento y la disponibilidad local, otro caso, es cuando se necesita escalar las escrituras y se necesita distribuir la carga entre los distintos nodos.        
El problema que tenemos es que se debe gestionar los conflictos de escritura y propagación de cambios que pueden llevar a problemas de consistencia, vimos de forma resumida que algunas de estas gestiones deberán realizarse con uso de timestamp, versionado de datos o a través del número de incremento de la clave primaria.       
Su configuración sigue la misma lógica anterior con algunos cambios, ahora los nodos maestros deben poder replicar y debe aplicarse valores específicos al archivo de configuración de MySQL, por último al momento de configurar los parámetros de replicación para cada nodo el atributo SOURCE_HOST debe utilizar el host del otro maestro.

Vimos que el modelo circular utiliza la misma lógica que el maestro-maestro pero en vez de ser dos nodos son un conjunto de N nodos que están organizados en un círculo, donde cada nodo replica sus datos al siguiente nodo en la secuencia.     
Cada nodo depende de los demás y si un nodo cae, los demás nodos pueden seguir funcionando sin interrupciones.     

Por último, vimos el modelo de replicación de grupo y le hicimos una distinción: a diferencia de los anteriores modelos este no era una topología.     
Esto se debe a algunos detalles, como que ahora se toman decisiones a través de la votación entre los distintos nodos a través de un algoritmo de consenso, donde se debe alcanzar un quórum.     
Gracias a este detalle ahora es necesario tener una cantidad mínima de nodos para funcionar, cuando antes no era así.   
También se cambia la denominación a los nodos: denominaremos primarios a aquellos que pueden escribir y secundarios a aquellos que solo pueden leer.     
Por último, a diferencia de las topologías se contiene dos modos o configuraciones: el Single-Primary y el Multi-Primary.   
Este cambio de modo permite modificar la forma en cómo se conectan los nodos y su direccionalidad, según el tipo de modo utilizado.   
Para el caso de Single-Primary observamos que es un enfoque del tipo maestro-esclavo, donde un nodo escribe y el resto replica.
Para el caso de Multi-Primary observamos que es un enfoque del tipo circular o maestro-maestro donde todos los nodos son primarios.   

La característica que más nos puede interesar en este modelo es su gestión automática.     
Por ejemplo, el sistema gestiona de forma autónoma la caída de un nodo primario o secundario ya que todos los nodos tienen la misma información y cualquiera de ellos puede tomar el tipo de "responsabilidad" requerido según el sistema lo decida, esto lo realiza a través del algoritmo de consenso (siempre y cuando se alcance el quórum).    
Si el nodo primario cae, se elige un nodo secundario para que lo sustituya temporal o permanentemente.   
Si un nodo secundario cae, no pasa nada, la información sigue estando en el resto de los nodos, el sistema intentará levantar nuevamente el nodo caído o esperará la intervención manual para que vuelva a aparecer, luego, lo pondrá al día con los datos faltantes.
Si bien parece ser todas ventajas, recordemos que este modelo es un poco más complejo de configurar y administrar, y dado que se utilizan algoritmos de consenso para garantizar la consistencia y la resolución de fallos, esto puede tener un impacto en el rendimiento debido a la necesidad de alcanzar consenso entre los nodos.

Desde el punto de vista práctico se llevó a cabo una implementación completa, avanzada y automatizada de los distintos modelos de replicación en MySQL.   
Se implementaron las topologías de replicación abordando los distintos tipos de escenarios, desde configuraciones tradicionales hasta arquitecturas complejas y altamente escalables.      
Observamos, gestionamos e implementamos la aplicación de distintos métodos de replicación como bin-log y GTID, entendiendo sus diferencias, ventajas y desventajas de implementación.  
Vimos un poco más en profundidad del ecosistema de MySQL a través de MySQL Router, MySQL AdminAPI e InnoDB Cluster y como en conjunto nos permiten crear y gestionar un clúster con alta disponibilidad, tolerante a fallos y sincronización junto a las mejoras de rendimientos generadas por MySQL Router a la hora de enrutar la información al mejor nodo disponible.  

Todo el proyecto fue automatizado a través de dos scripts principales: uno para la configuración de las distintas necesidades y el otro para la implementación de esas necesidades.   
Ambos trabajan en conjunto con un archivo de configuración haciendo posible que cada proceso se lleve a cabo sin repetición y tras un fallo, en caso de reintento, se siga desde donde se quedó.
También se implementó una solución de gestión de versiones que permite volver a una configuración anterior en caso de falla o necesidad, siendo sumamente útil para el escalado del proyecto sin realizar cambios manuales.
Se desarrolló una solución en Python donde se abstrajo los comportamiento de los nodos y un gestor de los mismos a través de distintos patrones necesarios.  
Utilizamos estas soluciones para realizar acciones de testeo, verificando la correcta creación, comunicación y consistencia de las distintos modelos de replicación.  
Por último, se provee una capa de monitoreo a través de Prometheus, Cadvisor y Grafana que nos permite monitorear en tiempo real las distintas bases de datos, sus contenedores y gestionarlo en gráficos o dashboards.

Los resultados obtenidos demostraron una reducción significativa en errores de configuración, failover automático en menos de 30 segundos, mejora sustancial en el rendimiento de escritura y reducción drástica en el tiempo de detección de problemas.      
La combinación de todas estas acciones nos permiten crear un sistema robusto y confiable para cualquiera de los casos de usos que pudiéramos tener en un entorno real y profesional.
La solución estableció un nuevo estándar enterprise para la gestión de bases de datos distribuidas, garantizando disponibilidad continua y escalabilidad bajo demanda para operaciones críticas del negocio.

## **Otros Proyectos**   
En esta sección encontrará los distintos proyecto que he realizado, puede ver el de su interés o aquellos que permiten solucionar alguna problematica de su empresa.   
Cada uno de ellos representan arquitecturas de referencia diseñadas específicamente para resolver problemáticas empresariales reales como: lentitud en procesos de datos, mala gobernanza o calidad de datos después de aplicar procesos de transformación, reporting inconsistente, infraestructuras frágiles y con falta de escalabilidad, problemas disponibilización de datos, patrones correctos de modelados, almacén de datos correcto para su caso de uso y su implementación, migración a entornos big data, etc.   

Cada desarrollo ofrece una solución completa (end-to-end), robusta y eficiente, implementada con tecnología de vanguardia y explicada en detalle desde el principio hasta el final.    
Encontrarás documentación exhaustiva que cubre la toma de decisiones, diseño arquitectónico, selección de tecnologías y proceso de implementación, complementada con fundamentos teóricos para facilitar su comprensión tanto para perfiles técnicos como de negocio.  
Puede utilizar la tabla de contenido para avanzar a las secciones de su interés y observar las imagenes de ejecución real del proyecto a medida que avanza en el.   

Todos los proyectos se resuelven de forma automatizada ya que incorporan un gestor CLI que automatiza completamente el despliegue, configuraciones, operaciones y cualquier otra necesidad.    
De esta forma con un solo comando cualquier usuario puede tener el sistema funcionando en minutos, sin necesidad de intervención manual o conocimiento técnico especializado, permitiendo evaluar la solución en condiciones reales de operación.

Recuerde que estas implementaciones no son solo demostraciones técnicas, sino propuestas prácticas y extrapolables que muestran diferentes enfoques para resolver desafíos complejos en entornos empresariales.

Le invito a explorar los repositorios para descubrir cómo estas soluciones pueden aplicarse en su contexto específico.   

Estos Proyectos son:       
- **Infraestructura Big Data: Cluster Hadoop & Estrategías De Migración Multi-Herramienta**     
  Enfocado para organizaciones con data warehouses tradicionales que enfrentan limitaciones críticas de escalabilidad cuando los volúmenes de datos superan la capacidad de sistemas relacionales convencionales.   
  La migración hacia entornos Big Data representa un desafío técnico complejo que consume meses de planificación y ejecución, con altos riesgos de interrupción operativa y pérdida de integridad de datos.   
  La falta de estrategias de migración probadas genera incertidumbre en la transición, mientras la carencia de interfaces unificadas limita el acceso a datos distribuidos para equipos de negocio.    
  La dependencia de soluciones propietarias incrementa costos de licenciamiento y reduce flexibilidad arquitectónica, afectando la capacidad de adaptación a nuevas fuentes de datos y casos de uso analítico.

  Se diseña e implementa una plataforma Big Data enterprise que migra data warehouse dimensional completo desde SQL Server hacia arquitectura distribuida mediante cluster Hadoop pseudo-distribuido implementado desde binarios oficiales.    
  La solución consolida +12 servicios especializados incluyendo Hadoop 3.4.1 con NameNode, 3 DataNodes, ResourceManager y NodeManager configurados con replicación triple y tolerancia a fallos N-1.    
  El data warehouse distribuido se implementa con Apache Hive 3.1.3 y metastore PostgreSQL 17.5, proporcionando capacidad SQL sobre datos en HDFS.    
  Se desarrollan 3 estrategias de migración optimizadas: Apache Sqoop para transferencia batch masiva mediante MapReduce logrando 5x mayor velocidad que ETL tradicional, Apache NiFi para orquestación visual con capacidades de streaming que reduce tiempo de desarrollo en 60%, y BCP para transferencias críticas de alto rendimiento.    
  La arquitectura incluye Apache Hue como interfaz unificada que permite a equipos de negocio realizar análisis de forma autónoma sin dependencia de especialistas técnicos.    
  La automatización completa con Docker reduce tiempos de despliegue en 80% mediante gestor Bash que gestiona todo el ciclo de vida desde construcción hasta migración, estableciendo base escalable para analytics a nivel petabyte con configuración de memoria optimizada (4GB Map, 8GB Reduce) y balanceador de cluster con threshold del 10%.

  Tecnologías: Apache Hadoop 3.4.1, Apache Hive 3.1.3, Apache Sqoop 1.4.7, Apache NiFi 1.27, Apache Hue 4.11.0, PostgreSQL 17.5, SQL Server 2022, Docker, Bash 5.2.21, pgAdmin 4.

- **Enterprise Streaming Platform - Arquitectura Kappa: Procesamiento En Tiempo Real Para Mu Online**       
  Enfocado para organizaciones que enfrentan desafíos críticos en la transformación de flujos masivos de datos operativos en inteligencia empresarial accionable en tiempo real.    
  Empresas que dependen de plataformas digitales y sistemas transaccionales sufren consecuencias directas por la incapacidad de procesar eventos en tiempo real como: pérdida de oportunidades de monetización por falta de personalización inmediata, experiencias de usuario subóptimas que impactan retención, toma de decisiones reactiva basada en datos históricos en lugar de insights actualizados, e ineficiencias operativas por arquitecturas batch tradicionales que introducen latencias de horas o días.    
  El status quo de procesamiento por lotes limita la capacidad de reaccionar a patrones emergentes y comportamientos críticos, mientras la falta de escalabilidad en sistemas monolíticos impide manejar picos de carga impredecibles, resultando en pérdida de datos valiosos y erosión de la ventaja competitiva.   

  La solución implementa una plataforma de streaming enterprise que redefine el procesamiento de eventos mediante arquitectura Kappa completa, transformando datos operativos en inteligencia empresarial sub-minuto.    
  El núcleo tecnológico integra un cluster Kafka 3.7.2 con protocolo KRaft que elimina la dependencia de ZooKeeper garantizando 99.95% de disponibilidad y throughput de +10K eventos/segundo y menos gasto de recursos y fallos de un solo punto al evitar ZooKeeper, Apache Spark 3.5.7 con Structured Streaming para procesamiento exactly-once con micro-lotes de 30 segundos, y Delta Lake 3.3.2 con transacciones ACID y time travel para análisis históricos.     
  Un simulador avanzado modela entidades complejas con coherencia fuerte a través de pseudo-ORM personalizado y sistema de caché LRU que reduce consultas a base de datos en 80%, mientras la arquitectura sigue el flujo completo desde generación de eventos hasta almacenamiento multi-capa con MongoDB para auditoría paralela.   

  La automatización integral abarca gestor Bash unificado con comandos para despliegue completo en 5 minutos, orquestación Docker con 8 servicios containerizados y health checks automáticos, sistema de logs asíncrono con reducción del 70% en impacto I/O, y checkpointing robusto para garantizar procesamiento exactly-once.     
  Las innovaciones en gestión de datos incluyen coherencia fuerte sin distributed transactions mediante patrón CQRS optimizado, cache warming predictivo  basado en patrones temporales (precarga la memoria caché con datos que se espera que se necesiten), schema evolution sin downtime para migración gradual en streaming, graceful degradation que mantiene funcionalidad crítica durante fallos parciales y graceful shutdown para apagado seguro.     

  Las capacidades de escalabilidad demuestran escalado horizontal ilimitado para picos de carga con distribución automática, tolerancia a fallos N-1 en cluster Kafka con replicación factor 3, procesamiento distribuido en cluster Spark, y almacenamiento multi-capa que separa operacional, RAW y procesado.     

  Tecnologías: Python 3.12, Apache Kafka 3.7.2 (KRaft), Apache Spark 3.5.7, Delta Lake 3.3.2, MongoDB 8.0.9, SQLite3, Docker 28.2.2, Bash 5.2.21, con componentes especializados de procesamiento (Structured Streaming, Micro-batches, Watermarks), almacenamiento (Delta Lake ACID, MongoDB Document Store), mensajería (Kafka KRaft Cluster, Exactly-Once Semantics), y dependencias críticas como Spark SQL Kafka 0.10, Delta Spark, y Kafka Clients.

- **Plataforma de Datos Empresarial: Pipeline E2E, ETL Vectorizado, Orquestación Airflow, DW Dimensional y BI**
  Enfocado para organizaciones que enfrentan desafíos críticos en la gestión integral de datos empresariales, donde la información proveniente de múltiples fuentes operativas (ventas, compras, proveedores, empleados, gastos) converge sin una estrategia unificada.   
  Estas empresas sufren consecuencias directas como reporting inconsistente entre áreas, procesos ETL manuales que consumen días de procesamiento y son propensos a errores, falta de visibilidad unificada del negocio para la toma de decisiones estratégicas, y arquitecturas frágiles sin automatización que imposibilitan la escalabilidad.   
  La incapacidad para transformar datos crudos distribuidos en inteligencia accionable impacta directamente en la ventaja competitiva y eficiencia operacional, generando pérdidas financieras por decisiones basadas en información desactualizada o incompleta.

  La solución implementa una plataforma de datos empresarial completa que transforma datos operativos en inteligencia estratégica mediante un pipeline E2E automatizado.   
  El núcleo tecnológico integra un framework ETL modular en pandas con procesamiento vectorizado que acelera transformaciones en 40% y mejora la calidad de datos en 85%, procesando datasets heterogéneos (CSV, XLSX, etc) con detección automática de encoding y separadores (en caso de ser necesario).   
  La orquestación se realiza a través de DAGs complejos en Apache Airflow que logra 70% de mejora en velocidad mediante procesamiento concurrente y automatiza +20 horas semanales de trabajo manual, mientras el data warehouse dimensional Kimball implementado en SQL Server con SCD Tipo 2 optimiza el rendimiento de consultas en 60% y garantiza historización completa.

  La arquitectura en capas segmenta responsabilidades mediante redes Docker especializadas, donde la capa de orquestación gestiona Airflow con metadatos en MySQL y procesamiento Python, la capa de almacenamiento implementa el DW con modelo dimensional y sistema de comunicación event-driven, y la capa de visualización proporciona BI self-service con Apache Superset.   
  El sistema identifica y corrige 95% de incidencias en tiempo real mediante validación multi-capa que incluye detección de outliers por método IQR, gestión avanzada de duplicados (directos y no directos) con trazabilidad completa, normalización de formatos geográficos y desnormalización inteligente de fechas, nombres, productos y sociedades.

  La innovación clave incluye el sistema de comunicación event-driven mediante Listener Python que garantiza coordinación síncrona entre Airflow y SQL Server a través de base de datos dedicada, permitiendo solicitudes de creación de infraestructura, procesamiento de áreas de preparación y carga dimensional con confirmación de estado en tiempo real.   
  El framework de calidad establece data lineage completo desde datos brutos hasta dashboards ejecutivos mediante columnas de auditoría especializadas (Error_{campo}, {ID}_Actualizado, {ID}_Correcto), mientras el gestor CLI (en python usando el modulo Click) automatiza el ciclo de vida completo desde despliegue containerizado hasta operaciones de DAGs y monitoreo de servicios.

  Métricas de impacto cuantificables reportan procesamiento de 11 datasets empresariales con +50 atributos mediante +15 scripts especializados, eliminación de 20 horas semanales de trabajo manual, identificación y corrección de 12 tipos de errores críticos con trazabilidad completa en tablas auxiliares (tbl_errores), y establecimiento de un nuevo estándar de confiabilidad para la toma de decisiones ejecutivas.    
  La plataforma proporciona capacidades de self-service para usuarios no técnicos mediante dimensiones y hechos conformados en esquema estrella con Enterprise Bus Matrix definido, mientras el sistema de comunicación garantiza resiliencia mediante patrón productor-consumer con tabla de mensajes y estados (pendiente/procesado, OK/FAIL/ALREADY DONE).

  Tecnologías: Python 3.11-3.12, Apache Airflow 2.10.3, SQL Server 2022, MySQL 8.4.3, Apache Superset 3.1.3, Docker 26.1.1, con componentes especializados de procesamiento (pandas 2.1.4, numpy 1.26.3, chardet, openpyxl), almacenamiento (modelo dimensional Kimball, SCD Tipo 2, triggers, procedimientos almacenados, tablas auxiliares), orquestación (DAGs con BranchPythonOperator, TriggerDagRunOperator, PythonOperator y BashOperator) y sistema de comunicación (Listener). 

- **Enterprise Data Factory: ETL Automatizado Y Análisis Dimensional**     
  Enfocado a empresas de distribución multicanal con graves problemas de calidad de datos que le impiden la realización de análisis confiables, creando reporting inconsistente entre áreas, con realización de procesos ETL manuales propensos a errores que consumen días de procesamiento, y falta de visibilidad unificada del negocio para la toma de decisiones estratégicas.    
  Es la versión paralela de este proyecto pero utilizando otras tecnologías.   

  Se abordará una arquitectura frágil sin automatización, con fuentes de datos dispersas en formatos inconsistentes, duplicados críticos en registros maestros, falta de integridad referencial, y incapacidad para escalar procesamientos que realizan transformaciones manuales sin trazabilidad de errores que generaban desconfianza en los datos.       
  Se implementa una plataforma ETL industrializada que transforma los procesos manuales en flujos automatizados, reduciendo tiempos de procesamiento de días a minutos mediante grupos especializados en Apache NiFi con transformaciones multi-estrategia (ANSI SQL, Groovy, RecordPath y Expresiones REGEX).      
  Cada FlowFile es enriquecido con metadatos dinámicos que permiten enrutamiento automático y procesamiento contextual a través del lenguaje de expresión NiFi, permitiendo bifurcaciones condicionales y manejo granular de errores.        
  Se implementa controladores especializados para las conexiones JDBC optimizadas y la creación de esquema y serialización eficiente.      
  Los esquemas serán capas dinámica progresivas (Inicial, Intermedio, Final) que se adaptan a cada etapa de transformación manteniendo integridad de datos.     
  Cada transformación mantiene trazabilidad completa mediante columnas de error especializadas que permiten auditar el cambio de cada dato desde su origen hasta el modelo dimensional, facilitando la identificación de problemas upstream y la recuperación de falsos positivos.
  Se configura la infraestructura para procesamiento masivo sin pérdida de datos.    
  Se diseña e implementa un DW a través del modelado dimensional propuesto por Kimball con historización completa a través de SCD Tipo 2 mediante triggers automatizados y Enterprise Bus Matrix, logrando 92% de mejora en calidad de datos mediante normalización de formatos y gestión avanzada de duplicados (directos y no directos).   
  Toda esta información permite el BI self-service con Apache Superset, que ya estará configurado, con las credenciales y base de datos a consultar.   
  Sistema completamente autogestionado con gestor Bash que orquesta ciclo completo desde despliegue containerizado, la carga del template al canvas, configuración necesario para cada servicio, etc.  

  Tecnologías: Docker, Apache NiFi 1.27, SQL Server 2022, Apache Superset 3.1.3, Adminer 5.3.0, Bash 5.2.21.
  
- **Enterprise Data Warehouse: Implementación de Arquitecturas CIF, Kimball & Data Vault 2.0**      
  Enfocado para empresas que enfrentan desafíos críticos en la selección e implementación de su arquitectura de data warehouse: corporaciones que requieren una única fuente de la verdad pero no saben si invertir en un EDW normalizado, empresas en crecimiento que necesitan agilidad analítica sin comprometer escalabilidad, y organizaciones con entornos complejos que buscan máxima flexibilidad para integrar adquisiciones y cambios regulatorios.

  Se abordará la falta de criterios objetivos para seleccionar entre arquitecturas CIF, Multidimensional o Data Vault según contexto específico, el desconocimiento de trade-offs reales entre normalización, rendimiento y flexibilidad, y la dificultad para evaluar impactos en tiempo de implementación, costos de mantenimiento y complejidad técnica antes del despliegue.

  Dado estas problemáticas se implementa una plataforma comparativa que implementa tres arquitecturas completas de data warehouse sobre el mismo dataset empresarial, permitiendo evaluación real de cada enfoque:

  - Corporate Information Factory - CIF (Inmon) - Enfoque Corporativo:   
    Se diseña e implementa un EDW normalizado en 3NF/BCNF con +70 tablas que elimina 85% de redundancia a través de un modelo entidad-relación con integridad referencial estricta.   
    Se desarrollan Data Marts dependientes con modelado dimensional y estrategia SCD Tipo 2 para historización completa.    
    Ideal para corporaciones que priorizan consistencia y gobierno de datos como única fuente de la verdad.

  - Multidimensional (Kimball) - Enfoque Ágil:       
    Se construyen Data Marts independientes con esquemas estrella y copo de nieve optimizados para análisis.   
    Se implementa Enterprise Bus Matrix con dimensiones conformadas que permiten integración futura.   
    Enfoque Bottom-Up que reduce time-to-value de meses a semanas, perfecto para empresas medianas que buscan velocidad e insights rápidos.

  - Data Vault 2.0 - Enfoque Escalable:    
    Se implementa estructura Hubs-Links-Satellites con hash SHA256 unificado a través de +45 tablas especializadas.   
    Se modela capas RAW Vault para datos crudos y Business Vault para transformaciones con reglas de negocio.   
    Optimizado para entornos dinámicos con integraciones complejas, proporcionando trazabilidad 100% de cambios.

  Todos los DW consumiran un sistema fuente en MySQL con tablas transaccionales que simulan operaciones empresariales reales.   
  Se utilizará PostgreSQL para EDW normalizado y Data Vault, ClickHouse para Data Marts dimensionales.        
  Cada base de datos soportará la carga incremental a través de estrategía con Hash SHA256 calculado en base a sus atributos.   
  Se desplegará todos los servicios a través de docker utilizando el gestor Bash que orquesta y configura el despliegue multi-arquitectura.   

  Al final del proyecto se tendrán conocimientos de selección arquitectónica a través de la evaluación de 7 dimensiones: caso de uso, tamaño organizacional, presupuesto, equipo técnico, complejidad de fuentes, tiempo de implementación y flexibilidad requerida.   

  De esta forma se proporciona evidencia concreta y métricas reales para tomar decisiones de inversión en arquitectura de datos, demostrando capacidad para evaluar trade-offs complejos y alinear tecnología con objetivos estratégicos, reduciendo la incertidumbre en proyectos de data warehouse mediante comparativa empírica de enfoques.

  Tecnologías: Docker, MySQL 8.4.3, PostgreSQL 17.5, ClickHouse 25.6.2.5, Python, Bash 5.2.21, Adminer 5.3.0, DBeaver Cloud.   

- **Disponibilización De Datos - API de catálogo de contenido: EDA, canalización ETL y FastAPI con Redis**      
  Enfocado para aquellas organizaciones que manejan grandes volúmenes de datos distribuidos que enfrentan desafíos críticos en la disponibilización de información para la toma de decisiones.   
  Que pueden todavía tener procesos manuales de transformación que consumen tiempo y son propensos a errores, mientras la falta de una API unificada limita la integración con sistemas corporativos y la experiencia de usuario final.   
  La latencia en consultas impide análisis en tiempo real y reduce la capacidad de respuesta operativa, generando reporting inconsistente entre áreas y duplicación de esfuerzos en el procesamiento de datos.   
  Esta incapacidad para acceder a información confiable y actualizada impacta directamente en la ventaja competitiva y la eficiencia operacional.

  De esta forma se implementa una solución end-to-end que transforma datos crudos distribuidos en información estructurada y disponible mediante API REST de alto rendimiento con las mejores practicas.    
  La arquitectura orientada a servicios integra un pipeline ETL automatizado con Python y Pandas que procesa miles de registros aplicando reglas de calidad basadas en análisis exploratorio (EDA) comprehensivo, eliminando valores nulos, duplicados y redundancias mediante normalización de formatos y corrección de inconsistencias, logrando 85% de mejora en calidad de datos.    
  Se diseña e implementa modelo relacional avanzado en PostgreSQL con 15 tablas normalizadas que capturan relaciones complejas entre entidades sin redundancia.    
  La API FastAPI modular con +20 endpoints organizados en dominios funcionales implementa validación estricta con Pydantic, inyección de dependencias y documentación OpenAPI automática.    
  El sistema de caché Redis con políticas de expiración diferenciadas optimiza acceso a datos frecuentes, reduciendo latencia de segundos a milisegundos y mejorando rendimiento en 60% para consultas concurrentes.    
  La solución completa se containeriza con Docker y se automatiza mediante gestor Bash unificado que orquesta el ciclo completo desde transformación hasta despliegue, incluyendo sistema resiliente con reintentos automáticos y degradación elegante ante fallos de servicios dependientes.

  Tecnologías: Docker, Python 3.12, PostgreSQL 17, FastAPI, Redis, SQLAlchemy ORM, Uvicorn, Pydantic, FastAPI-Cache2, Pandas, PickleCoder, Bash 5.2

> [!TIP]   
> Si tienes alguna duda o quieres hacer networking puedes agregarme:  
> - [**Linkedin**](https://www.linkedin.com/in/matias-alvarez-g/)   












