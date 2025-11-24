from datetime import datetime
from os.path import abspath, join, dirname
from time import sleep
from sys import path

path.append(abspath(join(dirname(__file__), '../src')))
from test_topologias.TopologyTester import TopologyTester
# from src.models.Enums import NodeType
from src.models.NodeManager import NodeManager

class GroupTester(TopologyTester):

    def __init__(self, node_manager: NodeManager, is_single_primary: bool):
        super().__init__(node_manager)
        self.is_single_primary = is_single_primary

        self.nodos = self.node_manager.obtener_todos_los_nodos(exclude_normal=True)

        # Si es multi-primary todos son maestros
        self.maestros = self.node_manager.obtener_maestros() if is_single_primary else self.nodos
        self.esclavos = self.node_manager.obtener_esclavos () if is_single_primary else self.maestros

        self.paso_test_consistencia = False

    def test_online_status(self):
        '''Verifica que todos los nodos estén online.'''
        print('INFO ::: Verificando que todos los nodos estén online...')
        for nodo in self.nodos:
            if not nodo.conectar():
                print(f'ERROR ::: El nodo {nodo.nombre_servicio} no está online.')
                return False
        return True


    def test_data_consistency(self):
        '''Verifica que los datos se repliquen correctamente en la topología en grupo.'''
        print('INFO ::: Verificando consistencia de datos en topología en grupo...')

        data = {'Nombre' : 'Matias47TEST@GR', 'Apellido' : 'Alvarez', 'IdRol_Usuario' : 1, 'Tipo_Usuario' : 'Activo','Fecha_Alta' :  datetime.now(), 'Fecha_Baja' : None}
        QUERY = 'SELECT COUNT(*) FROM usuarios WHERE Nombre = "Matias47TEST@GR"'

        if self.is_single_primary: # Estmaos usando el modo single
            maestro = self.maestros[0]
            if not self.node_manager.insertar_registro_nodo_maestro(maestro=maestro, tabla='usuarios', data=data, print_msg=False):
                print('  ERROR ::: No se pudo insertar el registro en el maestro.')
                return False

            cant_ini = self.node_manager.consulta_agg(nodo=maestro, query=QUERY, print_msg=False)[0][0]
            sleep(6) 
            # Se verifica que los esclavos tengan el mismo registro
            for esclavo in self.esclavos:
                cant_fin = self.node_manager.consulta_agg(nodo=esclavo, query=QUERY, print_msg=False)[0][0]

                if cant_ini > cant_fin:
                    print(f'ERROR ::: El esclavo {esclavo.nombre_servicio} no tiene el registro insertado.')
                    return False

        # Multi-Primary: Se verifica que todos los maestros puedan insertar y replicar datos
        else: 
            for maestro in self.maestros:
                if not self.node_manager.insertar_registro_nodo_maestro(maestro=maestro, tabla='usuarios', data=data, print_msg=False):
                    print('  ERROR ::: No se pudo insertar el registro en el maestro.')
                    return False
                
                cant_ini = self.node_manager.consulta_agg(nodo=maestro, query=QUERY, print_msg=False)[0][0]
                sleep(6) 
                # Se verifica que los demás maestros tengan el mismo registro
                for otro_maestro in self.maestros:
                    if otro_maestro != maestro:
                        cant_fin = self.node_manager.consulta_agg(nodo=otro_maestro, query=QUERY, print_msg=False)[0][0]
                        if cant_ini > cant_fin:
                            print(f'  ERROR ::: El esclavo {esclavo.nombre_servicio} no tiene el registro insertado.')
                            return False

        self.paso_test_consistencia = True
        return True


    def test_insert_data(self):
        '''Verifica que los esclavos no puedan insertar datos en modo Single-Primary.'''
        print('INFO ::: Verificando inserción de datos en topología en grupo...')

        if self.is_single_primary:
            for esclavo in self.esclavos:
                data = {'Nombre' : 'MAtIaS', 'Apellido' : 'Alvarez', 'IdRol_Usuario' : 1, 'Tipo_Usuario' : 'Activo','Fecha_Alta' :  datetime.now(), 'Fecha_Baja' : None}

                if self.node_manager.insertar_registro_nodo_maestro(maestro=esclavo, tabla='usuarios', data=data, print_msg=False):
                    print(f'ERROR ::: El esclavo {esclavo.nombre_servicio} pudo insertar datos. [Esto no es COMPATIBLE CON Single-Primary]')
                    return False
        else:
             return self.paso_test_consistencia

        return True

