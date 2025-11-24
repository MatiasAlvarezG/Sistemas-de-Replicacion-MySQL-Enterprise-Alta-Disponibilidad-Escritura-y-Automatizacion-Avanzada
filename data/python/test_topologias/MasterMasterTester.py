from datetime import datetime
from os.path import abspath, join, dirname
from sys import path

path.append(abspath(join(dirname(__file__), '../src')))
from test_topologias.TopologyTester import TopologyTester
#from src.models.Enums import NodeType
from src.models.NodeManager import NodeManager

from time import sleep


class MasterMasterTester(TopologyTester):


    def __init__(self, node_manager: NodeManager):
        super().__init__(node_manager)
        self.maestros = self.node_manager.obtener_maestros()
        self.esclavos = self.node_manager.obtener_esclavos() 
        self.nodos = self.maestros + self.esclavos
        self.paso_test_consistencia = False

    def test_online_status(self):
        '''Verifica que todos los nodos estén online.'''
        print('INFO ::: Verificando que todos los nodos estén online...')
        maestros = self.maestros

        if len(maestros)!=2:
            raise ValueError('ERROR ::: Solo se necesitan dos nodos maestros!')
            #return False

        for nodo in maestros:
            if not nodo.conectar():
                print(f'  ERROR ::: El nodo {nodo.nombre_servicio} no está online.')
                return False

        return True


    def test_data_consistency(self):
        '''Verifica que los datos se repliquen correctamente entre los maestros.'''

        def insertar_y_consultar():
            QUERY = "SELECT COUNT(*) FROM usuarios"

            for i in range(0,2):
                inserta = maestro1 if i == 0 else maestro2
                consulta = maestro2 if i == 0 else maestro1

                if inserta == consulta or inserta.host == consulta.host:
                    print('  ERROR ::: Se esta insertando y consultado el mismo nodo')
                    return False

                nombre_ins = f'Matias47TEST_{i}'
                data = {'Nombre' : nombre_ins, 'Apellido' : 'Alvarez', 'IdRol_Usuario' : 1, 'Tipo_Usuario' : 'Activo','Fecha_Alta' :  datetime.now(), 'Fecha_Baja' : None}

                cant_filas_ini = self.node_manager.consulta_agg(nodo=consulta, query=QUERY, print_msg=False)[0][0]

                # Se inserta un registro 
                if not self.node_manager.insertar_registro_nodo_maestro(maestro=inserta, tabla='usuarios', data=data, print_msg=False):
                    print(f'  ERROR ::: No se pudo insertar el registro en el maestro {i+1}.')
                    return False
                sleep(6) 
                cant_filas_fin = self.node_manager.consulta_agg(nodo=consulta, query=QUERY, print_msg=False)[0][0]
                print(f'[TEST] {cant_filas_ini} | {cant_filas_fin}')

                if cant_filas_ini == cant_filas_fin:
                    print('  ERROR ::: El maestro consutlado no tiene el registro insertado.')
                    return False

            return True 
                    
        print('INFO ::: Verificando consistencia de datos entre maestros...')
        maestros = self.maestros
        maestro1, maestro2 = maestros[0], maestros[1]

        if maestro1 is None or maestro2 is None:
            print('  ERROR ::: Uno ó ambos maestros no esta activo.')
            return False

        if insertar_y_consultar():
            self.paso_test_consistencia  = True

        return self.paso_test_consistencia 



    def test_insert_data(self):
        '''Dado la naturaleza bidireccional se verifica el correcto funcionamiento en test_data_consistency()'''
        return self.paso_test_consistencia
