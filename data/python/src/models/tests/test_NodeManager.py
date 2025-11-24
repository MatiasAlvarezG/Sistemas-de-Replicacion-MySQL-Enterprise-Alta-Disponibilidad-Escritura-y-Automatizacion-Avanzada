import unittest
from time import sleep
from datetime import datetime
from random import randint

from os.path import abspath, join, dirname
from sys import path
path.append(abspath(join(dirname(__file__), '../..')))

from models.Enums import *
from models.NodeManager import NodeManager
from models.NodeMySQL import NodeMySQL 
from utils.utils import *

class TestNodeManager(unittest.TestCase):

    def test_0_comprobar_propiedades(self):
        self.assertEqual(manager.topologia, TOPOLOGIA)
        self.assertEqual(manager.direccion, DIRECCION)
        self.assertEqual(manager.data_sync, DATA_SYNC)
        self.assertEqual(manager.nodos,{NodeType.MASTER.name : [], NodeType.SLAVE.name : [], NodeType.NORMAL.name : []})
        self.assertEqual(manager._total_nodos, 0)
        self.assertTrue(manager.initialized)


    def test_1_agregar_nodo(self):
        ## Inserciones erroneas 
        self.assertFalse(manager.agregar_nodo(nodo=3))
        self.assertFalse(manager.agregar_nodo(nodo={}))
        self.assertFalse(manager.agregar_nodo(nodo=None, conectar=True))

        ## Inserciones correctas
        # Se agrega nodo 1 (maestro) y se conecta con la base de datos
        self.assertTrue(manager.agregar_nodo(nodo_1, conectar=True))
        self.assertEqual(manager._total_nodos, 1)
        self.assertEqual(len(manager.nodos[NodeType.MASTER.name]), 1)
        self.assertIsNotNone(nodo_1.connection)

        # Se agrega nodo 2 (esclavo 1) y no se conecta con la base de datos
        self.assertTrue(manager.agregar_nodo(nodo_2, conectar=False))
        self.assertEqual(manager._total_nodos, 2)
        self.assertEqual(len(manager.nodos[NodeType.SLAVE.name]), 1)
        self.assertIsNone(nodo_2.connection)

        # Se agrega nodo 3 (esclavo 2) y se conecta con la base de datos
        self.assertTrue(manager.agregar_nodo(nodo_3))
        self.assertEqual(manager._total_nodos, 3)
        self.assertEqual(len(manager.nodos[NodeType.SLAVE.name]), 2)
        self.assertIsNotNone(nodo_3.connection)


    def test_2_quitar_nodo(self):
        cant_nodos_actual = 3
        self.assertEqual(cant_nodos_actual, len(manager.obtener_maestros())+len(manager.obtener_esclavos()))

        ## Se elimina nodos actuales
        # Esclavo 2
        self.assertTrue(manager.quitar_nodo(nodo_3))

        with self.assertRaises(ValueError):
            manager.nodos[nodo_3.tipo_nodo.name].index(nodo_3)
 
        self.assertEqual(cant_nodos_actual-1, len(manager.obtener_maestros())+len(manager.obtener_esclavos()))
        self.assertEqual(len(manager.nodos[NodeType.SLAVE.name]), 1)
      
        # Esclavo 1
        self.assertTrue(manager.quitar_nodo(nodo_2))

        with self.assertRaises(ValueError):
            manager.nodos[nodo_2.tipo_nodo.name].index(nodo_2)
 
        self.assertEqual(cant_nodos_actual-2, len(manager.obtener_maestros())+len(manager.obtener_esclavos()))
        self.assertEqual(len(manager.nodos[NodeType.SLAVE.name]), 0)

        # Maestro
        self.assertTrue(manager.quitar_nodo(nodo_1))

        with self.assertRaises(ValueError):
            manager.nodos[nodo_1.tipo_nodo.name].index(nodo_1)
 
        self.assertEqual(cant_nodos_actual-3, len(manager.obtener_maestros())+len(manager.obtener_esclavos()))
        self.assertEqual(len(manager.nodos[NodeType.MASTER.name]), 0)


        # Se vuelve a agregar todos los nodos 
        self.assertTrue(manager.agregar_nodo(nodo_1, conectar=True))
        self.assertTrue(manager.agregar_nodo(nodo_2, conectar=True))
        self.assertTrue(manager.agregar_nodo(nodo_3, conectar=True))

        self.assertTrue(manager._total_nodos, 3)
        self.assertEqual(len(manager.obtener_maestros())+len(manager.obtener_esclavos()), 3)

    def test_3_eliminar_todos_los_nodos(self):
        self.assertTrue(manager._total_nodos, 3)

        manager.eliminar_todos_los_nodos(desconectar=True)
        self.assertEqual(manager._total_nodos, 0)
        self.assertEqual(len(manager.nodos[NodeType.SLAVE.name]), 0)
        self.assertEqual(len(manager.nodos[NodeType.MASTER.name]), 0)

        # Se vuelve a agregar todos los nodos 
        self.assertTrue(manager.agregar_nodo(nodo_1, conectar=True))
        self.assertTrue(manager.agregar_nodo(nodo_2, conectar=True))
        self.assertTrue(manager.agregar_nodo(nodo_3, conectar=True))

    def test_4_obtener_lista_maestros(self):
        resultado = manager.obtener_maestros()
        self.assertIsInstance(resultado, list)
        self.assertTrue(len(resultado), 1)
        
        self.assertEqual(resultado[0], nodo_1)

    def test_5_obtener_lista_esclavos(self):
        resultado = manager.obtener_esclavos()
        self.assertIsInstance(resultado, list)
        self.assertTrue(len(resultado), 3)

        self.assertEqual(resultado[0], nodo_2)
        self.assertEqual(resultado[1], nodo_3)

    def test_6_consulta_agg(self):
        ## Se verifica la misma cantidad de filas en cada nodo

        for nodo in [nodo_1, nodo_2, nodo_3]:
          cant_filas = nodo.consultar(query='SELECT COUNT(*) FROM usuarios')[0][0]
          self.assertEqual(manager.consulta_agg(nodo, query="SELECT COUNT(*) FROM usuarios")[0][0], cant_filas)
          self.assertEqual(manager.consulta_agg(nodo, query=None, clausura='*', tabla='usuarios', condicion=None, agg="COUNT")[0][0], cant_filas)

          # Se verifica que si no se pasa una clausura se utiliza por defecto '*'
          self.assertEqual(manager.consulta_agg(nodo, query=None, clausura=None, tabla='usuarios', condicion=None, agg="COUNT")[0][0], cant_filas)

          # Se verifica que si se pasa una funcion de agregación que no existe retorna False
          self.assertFalse(manager.consulta_agg(nodo, query=None, clausura='*', tabla='usuarios', condicion=None, agg="MATIAS-ALVAREZ-DATA-ENGINEER"))

          # se verifica que si no se pasa una tabla retorna False
          self.assertFalse(manager.consulta_agg(nodo, query=None, clausura='IdUsuario', tabla=None, condicion=None, agg="MAX"))
          self.assertFalse(manager.consulta_agg(nodo, query=None, clausura='*', tabla='MATIAS-ALVAREZ-DATA-ENGINEER', condicion=None, agg="SUM"))


    def test_7_insertar_registro_nodo_maestro(self):
        # Se pasa una tabla erronea
        self.assertFalse(manager.insertar_registro_nodo_maestro(maestro=nodo_1, tabla='MATIAS_ALVAREz_DE', data={'a' : 1}))

        # Se pasa data erronea
        self.assertFalse(manager.insertar_registro_nodo_maestro(maestro=nodo_1, tabla='roles', data=object()))

        # Se pasa un maestro
        cant_roles_pre = manager.consulta_agg(nodo_1, query=None, clausura='*', tabla='roles', agg='COUNT')[0][0]
        self.assertTrue(manager.insertar_registro_nodo_maestro(maestro=nodo_1, tabla='roles', data={'IdRol' : randint(1,1000)+5*(3+randint(1,8)), 'rol' : randint(1,1000)+5*(3+randint(1,8))}))
        cant_roles_post = manager.consulta_agg(nodo_1, query=None, clausura='*', tabla='roles', agg='COUNT')[0][0]
        self.assertEqual(cant_roles_pre+1, cant_roles_post)

        # No se pasa un maestro
        self.assertTrue(manager.insertar_registro_nodo_maestro(maestro=None, tabla='roles', data={'IdRol' : randint(1,1000)+5*(3+randint(1,8)), 'rol' : randint(1,1000)+5*(3+randint(1,8))}))
        self.assertEqual(cant_roles_post+1, manager.consulta_agg(nodo_1, query=None, clausura='*', tabla='roles', agg='COUNT')[0][0])

        # Se desactiva maestro y se vuelve a buscar un maestro activo
        nodo_1.enable = False
        # No hay mas nodos maestros disponibles, debe devolver False
        self.assertFalse(manager.insertar_registro_nodo_maestro(maestro=None, tabla='roles', data={'IdRol' : randint(1,1000)+5*(3+randint(1,8)), 'rol' : randint(1,1000)+5*(3+randint(1,8))}))
        nodo_1.enable = True

        # Se elimina el nodo maestro
        manager.quitar_nodo(nodo_1)
        # Se intenta insertar
        self.assertFalse(manager.insertar_registro_nodo_maestro(maestro=None, tabla='roles', data={'IdRol' : randint(1,1000)+5*(3+randint(1,8)), 'rol' : randint(1,1000)+5*(3+randint(1,8))}))

        # Se vuelve a arggrar nodo maestro
        self.assertTrue(manager.agregar_nodo(nodo_1, conectar=True))

    def test_8_obtener_nodo(self):
        # Se obtiene un nodo maestro 
        self.assertEqual(manager.obtener_nodo(tipo=NodeType.MASTER.name, aleatorio=False), nodo_1)

        # Se obtiene nodo esclavo 1
        self.assertEqual(manager.obtener_nodo(tipo=NodeType.SLAVE.name, aleatorio=False), nodo_2)

        ## Se obtiene nodo esclavo ACTIVO
        # Se desactiva nodo esclavo 1 
        nodo_2.enable=False
        self.assertEqual(manager.obtener_nodo(tipo=NodeType.SLAVE.name, activo=True, aleatorio=False), nodo_3)

        # Se desactiva tambien nodo esclavo 2
        nodo_3.enable=False
        self.assertEqual(manager.obtener_nodo(tipo=NodeType.SLAVE.name, activo=True, aleatorio=False), None)

        nodo_2.enable=True
        nodo_3.enable=True



if __name__ == '__main__':
    print("IMPORTANTE ::: EL TEST PARA EL MODELO NodeManager ESTA PENSADO PARA LA TOPOLOGÍA MAESTRO-ESCLAVO. Si esta configurado Maestro-Maestro ó Circular los test fallarán ya que utiliza master_1 y slave 1 y 2")
    print("RECUERDE TENER master_1 , slave_1 y slave_2 EN FUNCIONAMIENTO Y HABER EJECUTADO $DIR_PROYECTO/ejecutar_proyecto.sh -m ")
    sleep(5)

    NOMBRE_SERVICIO_1 = 'mysql_proyecto_replicate_master_1'
    NOMBRE_SERVICIO_2 = 'mysql_proyecto_replicate_slave_1'
    NOMBRE_SERVICIO_3 = 'mysql_proyecto_replicate_slave_2'

    IP_1 = obtener_ip_contenedor(nombre_contenedor=NOMBRE_SERVICIO_1)
    IP_2 = obtener_ip_contenedor(nombre_contenedor=NOMBRE_SERVICIO_2)
    IP_3 = obtener_ip_contenedor(nombre_contenedor=NOMBRE_SERVICIO_3)
    
    for i, IP in enumerate([IP_1, IP_2, IP_3]):
        if IP is None:
            raise ValueError(f'ERROR ::: No se puede conseguir la IP_{i}. Verifique que el servicio esta ON')
        else:
            print(f'[OK] IP : {IP}')
    sleep(1)

    nodo_1 = NodeMySQL(
        nombre_servicio=NOMBRE_SERVICIO_1,
        host=IP_1,
        port=3306,
        tipo_nodo=NodeType.MASTER,
        enable=True
    )

    nodo_2 = NodeMySQL(
        nombre_servicio=NOMBRE_SERVICIO_2,
        host=IP_2,
        port=3306,
        tipo_nodo=NodeType.SLAVE,
        enable=True
    )

    nodo_3 = NodeMySQL(
        nombre_servicio=NOMBRE_SERVICIO_3,
        host=IP_3,
        port=3306,
        tipo_nodo=NodeType.SLAVE,
        enable=True
    )

    TOPOLOGIA = TopologyType.MASTER_SLAVE
    DIRECCION = 'U'
    DATA_SYNC = {'type': DataSyncType.ASYNC, 'timeout': 10000, 'replica_count': 1}


    manager=NodeManager(topologia=TOPOLOGIA, direccion='U', data_sync=DATA_SYNC)

    unittest.main()