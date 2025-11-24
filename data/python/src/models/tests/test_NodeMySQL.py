import unittest

from os.path import abspath, join, dirname
from sys import path
from time import sleep

path.append(abspath(join(dirname(__file__), '../..')))

from models.Enums import NodeType
from models.NodeMySQL import NodeMySQL
from utils.utils  import *

from datetime import datetime

class TestNodeMySQL(unittest.TestCase):
    def setUp(self):
        '''Configura un nodo de MySQL para las pruebas.'''
        self.nodo = NodeMySQL(
            nombre_servicio=NOMBRE_SERVICIO,
            host=IP,
            port=3306,
            tipo_nodo=NodeType.MASTER,
            enable=True
        )

        self.reg_ins = {'Nombre' : 'Matias47', 'Apellido' : 'Alvarez', 'IdRol_Usuario' : 1, 'Tipo_Usuario' : 'Activo','Fecha_Alta' :  datetime.now(), 'Fecha_Baja' : None}
        self.reg_ins2 = {'Nombre' : 'MatiasDE', 'Apellido' : 'Alvarez', 'IdRol_Usuario' : 1, 'Tipo_Usuario' : 'Activo', 'Fecha_Alta' :  datetime.now(), 'Fecha_Baja' : None}
        self.reg_ins3 = {'Nombre' : 'MatiasDataEngineer', 'Apellido' : 'Alvarez', 'IdRol_Usuario' : 1, 'Tipo_Usuario' : 'Activo', 'Fecha_Alta' :  datetime.now(), 'Fecha_Baja' : None}

    def test_1_inicializacion(self):
        '''Verifica que el nodo se inicializa correctamente.'''
        self.assertEqual(self.nodo.nombre_servicio, NOMBRE_SERVICIO)
        self.assertEqual(self.nodo.host, IP)
        self.assertEqual(self.nodo.port, 3306)
        self.assertEqual(self.nodo.tipo_nodo, NodeType.MASTER)
        self.assertTrue(self.nodo.enable)


    def test_2_conectar_y_desconectar(self):
        '''Verifica la conexión y desconexión de la base de datos.'''
        # connection debe ser None porque no se habilitó la conexión
        self.assertIsNone(self.nodo.connection)
        
        # Se intenta desconectar cuando no hay conexion
        self.assertFalse(self.nodo.desconectar())
        
        # Se conecta
        self.assertTrue(self.nodo.conectar())
        # Se verifica el cambio de estado de connection
        self.assertIsNotNone(self.nodo.connection)

        # Se desconecta
        self.assertTrue(self.nodo.desconectar())
        
        # Se verifica el cambio de estado de connection
        self.assertIsNone(self.nodo.connection)

        # Se vuelve a conectar
        self.assertTrue(self.nodo.conectar())


    def test_3_verificar_tabla(self):
        '''Verifica que la tabla es válida.'''
        self.assertTrue(self.nodo.__verificar_tabla__('usuarios'))
        self.assertTrue(self.nodo.__verificar_tabla__('roles'))
        self.assertFalse(self.nodo.__verificar_tabla__('TABLA_INVALIDA'))


    def test_4_verificar_data(self):
        '''Verifica el método __verificar_data__() que se encarga de garantizar un diccionario con elementos.'''
        self.assertTrue(self.nodo.__verificar_data__({'Nombre': 'Matias'}))
        self.assertFalse(self.nodo.__verificar_data__(None))
        self.assertFalse(self.nodo.__verificar_data__({}))
        self.assertFalse(self.nodo.__verificar_data__(dict()))


    def test_5_insertar(self):
        '''Verifica la inserción de datos en la base de datos.'''

        # Tabla erronea
        self.assertFalse(self.nodo.insertar(tabla='MatiasA', data={'rol' : 'Data Engineer'}))

        # Data erronea
        self.assertFalse(self.nodo.insertar(tabla='usuarios', data=set()))
        self.assertFalse(self.nodo.insertar(tabla='usuarios', data=[{'nombre' : 'Matias'}]))
        self.assertFalse(self.nodo.insertar(tabla='usuarios', data=None))
        self.assertFalse(self.nodo.insertar(tabla='usuarios', data=1))
        self.assertFalse(self.nodo.insertar(tabla='usuarios', data='Matias'))

        # Se intenta insertar con columnas que no existen en la tabla
        self.assertFalse(self.nodo.insertar(tabla='usuarios', data={'Nombre$' : 'Matias', 'Apellido$' : 'Alvarez'}))
        self.assertFalse(self.nodo.insertar(tabla='usuarios', data={'Nomb|re' : 'Matias47', 'Apellido' : 'Alvarez', 'IdRol_Usuario' : 1, 'Tipo_Usuario' : 'Activo','Fecha_Alta' :  datetime.now(), 'Fecha_Baja' : None}))
        # Inserción para tabla usuarios que se intenta insertar en roles
        self.assertFalse(self.nodo.insertar(tabla='roles', data=self.reg_ins))

        ## Inserciones correctas

        # Cantidad de filas iniciales
        cant_filas_ini = self.nodo.consultar(query='SELECT COUNT(*) FROM usuarios')[0][0]

        # Insercion 1
        self.assertTrue(self.nodo.insertar('usuarios', self.reg_ins))
        cant_filas_pos_ins = self.nodo.consultar(query='SELECT COUNT(*) FROM usuarios')[0][0]
        self.assertEqual(cant_filas_ini+1, cant_filas_pos_ins)
        
        # Insercion 2
        fila = {'Nombre' : 'TEST', 'Apellido' : 'TEST', 'IdRol_Usuario' : 1, 
                'Tipo_Usuario' : 'Activo','Fecha_Alta' :  datetime.now(), 'Fecha_Baja' : None}
        self.assertTrue(self.nodo.insertar('usuarios', fila))
        cant_filas_pos_ins = self.nodo.consultar(query='SELECT COUNT(*) FROM usuarios')[0][0]
        self.assertEqual(cant_filas_ini+2, cant_filas_pos_ins)


    def test_6_consultar(self):
        '''Verifica la consulta de datos en la base de datos. Retorna una lista'''

        # Se crea una consulta sin query y nombre de tabla erronea. Retorna None
        resultado = self.nodo.consultar(query=None, tabla='MatiasA_DE', condicion=None)
        self.assertIsNone(resultado)
        
        # Se obtiene cuantos usuarios tienen IdRol 4
        cant_idrol_4 = self.nodo.consultar(query='SELECT COUNT(*) FROM usuarios WHERE IdRol_Usuario=4', tabla=None, condicion=None)[0][0]

        # Se crea una consulta sin qeury y con condición y tabla (obtener aquellos usuarios con IdRol = 4)
        resultado = self.nodo.consultar(query=None, tabla='usuarios', condicion='IdRol_Usuario=4')
        self.assertIsInstance(resultado, list)
        self.assertGreaterEqual(len(resultado), cant_idrol_4)

        resultado = self.nodo.consultar(query='SELECT * FROM usuarios WHERE IdRol_Usuario=4', tabla=None, condicion=None)
        self.assertIsInstance(resultado, list)
        self.assertGreaterEqual(len(resultado), cant_idrol_4)

        # Se crea una consulta con query válida (debe devolver la cantidad de registros)
        resultado = self.nodo.consultar(query=None, tabla='usuarios', condicion=None)
        cant_filas = self.nodo.consultar(query='SELECT COUNT(*) FROM usuarios')[0][0]
        self.assertIsInstance(resultado, list)
        self.assertEqual(len(resultado), cant_filas)

        # Se crea una consulta con query válida y con: condicion y tabla (debe ignorarse estas dos)
        resultado = self.nodo.consultar(query='SELECT * FROM roles WHERE rol="Data Engineer"', tabla='usuarios', condicion='Nombre = "saitaM"')
        cant_filas = self.nodo.consultar(query='SELECT COUNT(*) FROM roles WHERE rol="Data Engineer"')[0][0]
        self.assertIsInstance(resultado, list)
        self.assertEqual(len(resultado), cant_filas)


    def test_7_actualizar(self):
        '''Verifica la actualización de datos en la base de datos.'''

        # Se inserta un registros con Nombre MatiasDE
        self.assertTrue(self.nodo.insertar(tabla='usuarios', data=self.reg_ins2))

        # Se pasa una tabla erronea
        self.assertFalse(self.nodo.insertar(tabla='MatiasAlvarezDE', data=self.reg_ins2))

        # Se pasa un argumento data erroneo
        self.assertFalse(self.nodo.actualizar(tabla='usuarios', data=None, condicion='1=1', force=False))
        self.assertFalse(self.nodo.actualizar(tabla='usuarios', data=1, condicion='1=1', force=False))
        self.assertFalse(self.nodo.actualizar(tabla='usuarios', data={}, condicion='1=1', force=False))

        # No se pasa condicion y force=False
        self.assertFalse(self.nodo.actualizar(tabla='usuarios', data={}, condicion=None, force=False))

        ## No se pasa condicion y force True
        # Se inserta tres registros iguales y se fuerza a actualizar todos
        for _ in range(0, 3):
            self.assertTrue(self.nodo.insertar(tabla='usuarios', data=self.reg_ins3))

        # Se actualiza el nombre de todos los registros de usuarios a "Matias47DataE"
        cant_filas_usuarios = self.nodo.consultar(query='SELECT COUNT(*) FROM usuarios')[0][0]
        self.assertTrue(self.nodo.actualizar(tabla='usuarios', data={'Nombre' : 'Matias47DataE'}, condicion=None, force=True))
        cant_filas_usuarios_con_nuevo_nombre = self.nodo.consultar(query='SELECT COUNT(*) FROM usuarios WHERE Nombre="Matias47DataE"')[0][0]
        self.assertEqual(cant_filas_usuarios, cant_filas_usuarios_con_nuevo_nombre)


    def test_8_eliminar(self):
        '''Verifica la eliminación de datos en la base de datos.'''
        # Se inserta registro con nombre MatiasDE
        self.nodo.insertar('usuarios', self.reg_ins2)

        # Se calcula la cantidad de filas luego de insertar
        cant_filas_pre_eliminar = self.nodo.consultar(query='SELECT COUNT(*) FROM usuarios')[0][0]
        cant_filas_cumple_cond = self.nodo.consultar(query='SELECT COUNT(*) FROM usuarios where Nombre="MatiasDE"')[0][0]

        # Se elimina el registro
        self.assertTrue(self.nodo.eliminar('usuarios', condicion='Nombre = "MatiasDE"'))

        # Se calcula la cantidad de filas luego de eliminar
        cant_filas_post = self.nodo.consultar(query='SELECT COUNT(*) FROM usuarios')[0][0]

        # Se verifica que ahora tengan la misma cantidad 
        self.assertEqual(cant_filas_pre_eliminar-cant_filas_cumple_cond, cant_filas_post)

        # Se verifica que no se puede eliminar sin una condicion
        self.assertFalse(self.nodo.eliminar('usuarios', condicion=None))


if __name__ == '__main__':
    print('RECORDAR QUE SE ESTA UTILIZANDO LA API DE DOCKER PARA OBTENER LA IP DEL SERVICIO')
    print('EN CASO QUE LA VERSIÓN DE DOCKER CAMBIE Y NO PUEDA INTERACTUAR CON LA VERSION DE LA API USADA DEBE PROVEER LA IP DEL CONTENEDOR DE FORMA MANUAL')
    sleep(3)

    NOMBRE_SERVICIO='mysql_proyecto_replicate_master_1'
    IP=obtener_ip_contenedor(nombre_contenedor=NOMBRE_SERVICIO)

    if IP is None:
        raise ValueError(f'ERROR ::: No se puede conseguir la IP de {NOMBRE_SERVICIO}. Verifique que el servicio esta ON')
    else:
       print(f'[OK] IP : {IP}')
       sleep(1)

    unittest.main()
