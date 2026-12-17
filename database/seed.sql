-- CodeCube · seed.sql (importar DESPUÉS de schema.sql)
SET NAMES utf8mb4;

INSERT INTO objetivos (clave, nombre, color, orden) VALUES
('din','Dinero','#FFC800',1),('eje','Ejercicio','#EA4B4B',2),('cam','Caminar','#58CC02',3),
('est','Estudiar','#1CB0F6',4),('coc','Cocina','#FF9600',5),('fra','Frases','#CFC9B8',6);

INSERT INTO temporadas (numero, nombre, inicio, fin, estado) VALUES
(1,'Temporada 1','2027-01-01','2027-01-31','activa');

INSERT INTO insignias (clave, nombre, color, descripcion) VALUES
('fundador','Fundador T1','#FFC800','Entraste en la temporada 1'),
('cubo','Cubo completado','#58CC02','Completaste un cubo'),
('racha7','Racha 7','#FF9600','7 días seguidos');

INSERT INTO retos (titulo, como_hacerlo, evidencia_valida, minutos, objetivo_id, tipo, puntos, otorga_hielo) VALUES
('Camina 15 minutos sin celular','Sal a caminar con el celular guardado. Al volver, anota tus pasos.','Captura de pasos, foto o nota breve',15,3,'diario',10,0),
('Cocina algo con 3 ingredientes','Cualquier platillo vale. Cuenta qué usaste.','Foto del platillo o nota',30,5,'admin',15,1),
('Vende o regala algo que ya no uses','Cuenta qué fue y a quién.','Captura del mensaje o nota',30,1,'admin',15,0);

-- Para ser admin: registra tu cuenta en la app y luego ejecuta (con tu correo):
-- UPDATE usuarios SET rol='admin', correo_verificado=1 WHERE correo='tu@correo.com';
