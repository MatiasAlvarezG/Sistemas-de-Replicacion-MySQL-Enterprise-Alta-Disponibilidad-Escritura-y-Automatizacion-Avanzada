from datetime import datetime
from os.path import abspath, join, dirname
from sys import path
from time import sleep
path.append(abspath(join(dirname(__file__), '../src')))
from test_topologias.TopologyTester import TopologyTester
#from src.models.Enums import NodeType
from src.models.NodeManager import NodeManager

class CircularTester(TopologyTester):


    def __init__(self, node_manager: NodeManager):
        super().__init__(node_manager)
        self.maestros = self.node_manager.obtener_maestros()
        self.nodos = self.maestros
        self.paso_test_consistencia = False


    def test_online_status(self):
        '''Verifica que todos los nodos estén online.'''
        print('INFO ::: Verificando que todos los nodos estén online...')
        maestros = self.maestros

        if len(maestros)<=1:
            raise ValueError('ERROR ::: Se necesitan dos ó más nodos maestros!')

        for nodo in maestros:
            if not nodo.conectar():
                print(f'  ERROR ::: El nodo {nodo.nombre_servicio} no está online.')
                return False

        return True


    def test_data_consistency(self):
        '''Verifica que los datos se repliquen correctamente entre los maestros.'''

        def insertar_y_consultar():
            for i in range(0,N-1):
                inserta = maestros[i+1]

                nombre_ins = f'MatiasALV_DataE_TEST_{i}'
                data = {'Nombre' : nombre_ins, 'Apellido' : 'Alvarez', 'IdRol_Usuario' : 1, 'Tipo_Usuario' : 'Activo','Fecha_Alta' :  datetime.now(), 'Fecha_Baja' : None}

                # Se inserta un registro 
                if not self.node_manager.insertar_registro_nodo_maestro(maestro=inserta, tabla='usuarios', data=data, print_msg=False):
                    print(f'  ERROR ::: No se pudo insertar el registro en el maestro {i+1}.')
                    return False

                cant_ini = self.node_manager.consulta_agg(nodo=inserta, tabla='usuarios', agg='COUNT')[0][0]
                sleep(6) 

                consultar = maestros.copy()
                consultar.pop(i)

                while len(consultar) > 0:
                    consulta = consultar.pop(0)
                    cant_fin = self.node_manager.consulta_agg(nodo=consulta, tabla='usuarios', agg='COUNT', print_msg=False)[0][0]

                    if cant_ini > cant_fin:
                        print(f'  ERROR ::: El maestro consultado ({consulta.nombre_servicio}) no tiene el registro insertado.')
                        return False

            return True 
                    
        print('INFO ::: Verificando consistencia de datos entre maestros...')
        maestros = self.maestros
        N = len(maestros)

        if insertar_y_consultar():
            self.paso_test_consistencia  = True

        return self.paso_test_consistencia 


    def test_insert_data(self):
        '''Dado la naturaleza bidireccional se verifica el correcto funcionamiento en test_data_consistency()'''
        return self.paso_test_consistencia