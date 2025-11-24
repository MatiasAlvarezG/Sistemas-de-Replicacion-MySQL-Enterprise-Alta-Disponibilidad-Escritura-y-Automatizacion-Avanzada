from os.path import abspath, join, dirname
from os import getcwd
from sys import path, argv
path.append(abspath(join(dirname(__file__), '../src')))
from models.NodeMySQL import NodeMySQL
from models.NodeManager import NodeManager
from models.Enums import *
from utils.utils import *
from test_topologias.MasterSlaveTester import MasterSlaveTester
from test_topologias.MasterMasterTester import MasterMasterTester
from test_topologias.CircularTester import CircularTester
from test_topologias.GroupTester import GroupTester


def agregar_nodo(tipo):
    '''Obtiene la IP del contenedor, crea el nodo y lo agrega al grupo.'''

    for m in range(0, MAX_MASTER if tipo == NodeType.MASTER else MAX_SLAVE):
        servicio = f'{SERVICES_NAME_MASTER}{m+1}' if tipo == NodeType.MASTER else f'{SERVICES_NAME_SLAVE}{m+1}'
        IP = obtener_ip_contenedor(nombre_contenedor=servicio) 

        nodo = NodeMySQL(nombre_servicio=servicio, 
                     host=IP, 
                     port=3306, 
                     tipo_nodo=tipo, 
                     enable=True, region='SA')

        node_manager.agregar_nodo(nodo, conectar=True, print_msg=False)


def nivel_de_sync(nivel):
    '''Retorna el tipo de nivel de sincronización'''
    return DataSyncType.ASYNC if nivel=='ASYNC' else (DataSyncType.SEMI_SYNC if nivel=='SEMI-SYNC' else DataSyncType.SYNC)


if __name__ == '__main__':
    # Se obtiene el archivo de configuración
    if len(argv) >= 2:
       FILE_CONF = argv[1]
    else:
       FILE_CONF = join(abspath(join(dirname(__file__))), '../../mysql/conf/conf.dat')

    if not exists(FILE_CONF):
        raise FileNotFoundError(f'ERROR ::: El archivo de configuración no existe! ({FILE_CONF})')

    DATOS_A_OBTENER=['TOP_TYPE','TYPE_SYNC', 'SET_TIMEOUT', 'SET_REPLICA_COUNT', 'SERVICES_NAME_MASTER', 'MAX_MASTER', 'MAX_SLAVE', 'SERVICES_NAME_SLAVE', 'NAME_DB']

    DICT_RTAS = get_conf(FILE_CONF, DATOS_A_OBTENER)

    # Tipo de topología
    TOP_TYPE = str(DICT_RTAS['TOP_TYPE']).upper()

    # Nombre los contenedores
    SERVICES_NAME_MASTER = DICT_RTAS['SERVICES_NAME_MASTER'] 
    SERVICES_NAME_SLAVE = DICT_RTAS['SERVICES_NAME_SLAVE'] 

    # Cantidad de nodos
    MAX_MASTER = int(DICT_RTAS['MAX_MASTER'])
    MAX_SLAVE = int(DICT_RTAS['MAX_SLAVE'])

    # Nivel de sincronización
    TYPE_SYNC = str(DICT_RTAS['TYPE_SYNC']).upper() 
    SET_TIMEOUT = int(DICT_RTAS['SET_TIMEOUT'])
    SET_REPLICA_COUNT = int(DICT_RTAS['SET_REPLICA_COUNT'])

    # Nombre de la base de datos
    NAME_DB = DICT_RTAS['NAME_DB'] 

    # No se realizó la configuración de alguna topología o se configuró un valor erroneo/no aceptado.
    if TOP_TYPE is None:
        raise TypeError('ERROR ::: No se tiene configurado el tipo de topología a utilizar. Por favor utilice $DIR_PROYECTO/ejecutar_proyecto.sh [-m|-M|-c|-g] para crear y configurar una topologia.')
                 

    # Topología Maestro-Esclavo
    if TOP_TYPE == 'ME':
        node_manager = NodeManager(topologia=TopologyType.MASTER_SLAVE, direccion='U', data_sync={'type': nivel_de_sync(TYPE_SYNC), 'timeout': SET_TIMEOUT, 'replica_count': SET_REPLICA_COUNT})
        MAX_MASTER=1

    # Topología Maestro-Maestro
    elif TOP_TYPE == 'MM':
        node_manager = NodeManager(topologia=TopologyType.MASTER_MASTER, direccion='B', data_sync={'type': nivel_de_sync(TYPE_SYNC), 'timeout': SET_TIMEOUT, 'replica_count': SET_REPLICA_COUNT})
        MAX_MASTER=2
        MAX_SLAVE=0

    # Topología Circular
    elif TOP_TYPE == 'C':
        node_manager = NodeManager(topologia=TopologyType.CIRCULAR, direccion='B', data_sync={'type': nivel_de_sync(TYPE_SYNC), 'timeout': SET_TIMEOUT, 'replica_count': SET_REPLICA_COUNT})
        MAX_SLAVE=0

    # Topología replicación en grupo single-primary
    elif TOP_TYPE == 'GRS':
        node_manager = NodeManager(topologia=TopologyType.GROUP_SINGLE_PRIMARY, direccion='U', data_sync={'type': nivel_de_sync(TYPE_SYNC), 'timeout': SET_TIMEOUT, 'replica_count': SET_REPLICA_COUNT})
        MAX_MASTER=1

    # Topología replicación en grupo multi-primary
    elif TOP_TYPE == 'GRM':
        node_manager = NodeManager(topologia=TopologyType.GROUP_MULTI_PRIMARY, direccion='B', data_sync={'type': nivel_de_sync(TYPE_SYNC), 'timeout': SET_TIMEOUT, 'replica_count': SET_REPLICA_COUNT})
        MAX_MASTER=1

    # Agregar nodos según topologia
    agregar_nodo(NodeType.MASTER)

    if TOP_TYPE not in ['C', 'MM']:
        agregar_nodo(NodeType.SLAVE)

    if node_manager.topologia == TopologyType.MASTER_SLAVE:
        tester = MasterSlaveTester(node_manager)
    elif node_manager.topologia == TopologyType.MASTER_MASTER:
        tester = MasterMasterTester(node_manager)
    elif node_manager.topologia == TopologyType.CIRCULAR:
        tester = CircularTester(node_manager)
    elif node_manager.topologia == TopologyType.GROUP_SINGLE_PRIMARY:
        tester = GroupTester(node_manager, is_single_primary=True)
    elif node_manager.topologia == TopologyType.GROUP_MULTI_PRIMARY:
        tester = GroupTester(node_manager, is_single_primary=False)

    tester.run_tests()



