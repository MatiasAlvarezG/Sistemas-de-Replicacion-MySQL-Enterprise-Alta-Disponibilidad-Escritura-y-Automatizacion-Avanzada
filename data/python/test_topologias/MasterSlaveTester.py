from datetime import datetime
from os.path import abspath, join, dirname
from sys import path

path.append(abspath(join(dirname(__file__), '../src')))
from test_topologias.TopologyTester import TopologyTester
#from src.models.Enums import NodeType
from src.models.NodeManager import NodeManager
from time import sleep

class MasterSlaveTester(TopologyTester):
    '''Clase para verificar la topología maestro-esclavo. Puede extenderse si se desea.'''


    def __init__(self, node_manager: NodeManager):
        super().__init__(node_manager)
        self.maestros = self.node_manager.obtener_maestros()
        self.esclavos = self.node_manager.obtener_esclavos () 
        self.nodos = self.maestros + self.esclavos


    def test_online_status(self):
        '''Se verifica que todos los nodos estén online.'''
        print('INFO ::: Verificando que todos los nodos estén online...')

        if len(self.nodos) == 0 :
            raise ValueError(f'ERROR ::: No hay ningún nodo ON!')

        for nodo in self.nodos:
            if not nodo.conectar():
                print(f'  ERROR ::: El nodo {nodo.nombre_servicio} no está online.')
                return False

        return True


    def test_data_consistency(self):
        '''Se verifica que los datos se repliquen correctamente en los esclavos.'''

        print('INFO ::: Verificando consistencia de datos en nodos esclavos...')
        maestro = self.maestros[0]
        data = {'Nombre' : 'Matias47TEST', 'Apellido' : 'Alvarez', 'IdRol_Usuario' : 1, 'Tipo_Usuario' : 'Activo','Fecha_Alta' :  datetime.now(), 'Fecha_Baja' : None}
        QUERY = 'SELECT COUNT(*) FROM usuarios WHERE Nombre = "Matias47TEST"'

        # Se inserta un registro en el maestro
        if not self.node_manager.insertar_registro_nodo_maestro(maestro=maestro, tabla='usuarios', data=data, print_msg=False):
            print('  ERROR ::: No se pudo insertar el registro en el maestro.')
            return False
                
        sleep(3) 

        # Se verifica que los esclavos tengan el mismo registro
        for esclavo in self.esclavos:
            resultado = self.node_manager.consulta_agg(nodo=maestro, query=QUERY, print_msg=False)[0][0]
            if resultado == 0:
                print(f'  ERROR ::: El esclavo {esclavo.nombre_servicio} no tiene el registro insertado.')
                return False

        return True


    def test_insert_data(self):
        '''Verifica que los esclavos no puedan insertar datos.'''
        print('INFO ::: Verificando que los esclavos no puedan insertar datos...')
        data = {'Nombre' : 'Matias47--', 'Apellido' : 'Alvarez', 'IdRol_Usuario' : 1, 'Tipo_Usuario' : 'Activo','Fecha_Alta' :  datetime.now(), 'Fecha_Baja' : None}

        # Si no existen esclavos entonces no pasa la prueba
        exito_test = len(self.esclavos)>0 

        for i, esclavo in enumerate(self.esclavos):

            esclavos_hermanos = self.esclavos.copy()
            esclavos_hermanos.pop(i)

            # Dado el tipo de configuración en esta topología y como se esta utilizando el usuario root 
            # El esclavo puede insertar un dato (incluso configurado el read_only=1) AUN ASI NO PUEDE REFLEJARSE EL MISMO EN EL RESTO DE NODOS. 
            # Esto sucede únicamente en esta topología.
            if self.node_manager.insertar_registro_nodo_maestro(maestro=esclavo, tabla='usuarios', data=data, print_msg=False):
                condicion_nombre = data['Nombre']

                # Se verifica en todos los esclavos restantes no hayan recibido la inserción
                while exito_test and len(esclavos_hermanos) > 0:
                    e = esclavos_hermanos.pop(0) 
                    resultado = e.consultar(query='SELECT COUNT(*) FROM usuarios WHERE Nombre = "{condicion_nombre}"', print_msg=False)[0][0]
                    exito_test = resultado == 0

                    # Se detecta que se reflejó el cambio
                    if not exito_test:
                        print(f'  ERROR ::: El esclavo {esclavo.nombre_servicio} pudo insertar datos.')

                    # Se elimina la información del nodo para mantener la integridad y consistencia de la replica.
                    esclavo.eliminar('usuarios', f'Nombre = "{condicion_nombre}"', print_msg=False) 

        if not exito_test:
            for nodo in self.nodos:
                nodo.eliminar('usuarios', f'Nombre = "{condicion_nombre}"', print_msg=False)   

        return exito_test