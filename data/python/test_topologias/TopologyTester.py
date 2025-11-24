from abc import ABC, abstractmethod
from src.models.NodeManager import NodeManager
from src.models.Enums import TopologyType
from time import sleep

class TopologyTester(ABC):

    def __init__(self, node_manager: NodeManager):
        self.node_manager = node_manager


    @abstractmethod
    def test_online_status(self):
        '''Verifica que todos los nodos estén online.'''
        pass


    @abstractmethod
    def test_data_consistency(self):
        '''Verifica la consistencia de los datos entre los nodos.'''
        pass


    @abstractmethod
    def test_insert_data(self):
        '''Verifica la inserción de datos y su replicación.'''
        pass


    def run_tests(self):
        '''Ejecuta todos los tests.'''

        def print_status(func):
            if func == True:
                print('  [OK]')
                RESULTADO['OK'] += 1
            else:
                print('  [FAIL]')
                RESULTADO['FAIL'] += 1

            sleep(SLEEP)

        SLEEP = 3
        NUM_TEST = 2 if self.node_manager.topologia.name in [TopologyType.MASTER_MASTER.name, TopologyType.CIRCULAR.name] else 3
        RESULTADO = {'OK' : 0, 'FAIL' : 0 }

        print('\n===========================================================')
        print(f'=== Iniciando tests para {self.node_manager.topologia} ===')
        print_status(self.test_online_status())
        print_status(self.test_data_consistency())

        # Se prueba la inserción de forma correcta en el test de consistencia previo
        if self.node_manager.topologia.name not in [TopologyType.CIRCULAR.name, TopologyType.MASTER_MASTER.name]:
            print_status(self.test_insert_data())
        print('=== Tests completados ===')

        print(f"TEST REALIZADOS: {NUM_TEST} => [OK] : {RESULTADO['OK']} | [FAIL] : {RESULTADO['FAIL']}")
        print('===========================================================\n')

