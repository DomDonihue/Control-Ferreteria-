# Control Ferretería — Resumen del sistema y manual de uso

Plataforma web de la Dirección de Obras Municipales de Doñihue para pedir, aprobar y controlar los materiales del contrato de suministro de ferretería (marco disponible $60.000.000).
Dirección: https://domdonihue.github.io/Control-Ferreteria-/

---

## 1. Qué hace el sistema

Cada pedido de materiales es una **solicitud** con su **expediente**. El expediente reúne todo el respaldo en un solo lugar:

solicitud → aprobación → hoja de solicitud (PDF) → guías de despacho → factura → cierre

Además:
- Lleva el **consumo del convenio**: tope, comprometido y saldo disponible.
- Numera las solicitudes solas (SM-2026-001 para materiales, OP-2026-001 para las de la Dirección de Obras).
- Avisa con una campana (y por correo) a quien tiene algo pendiente.
- Deja una **bitácora inmutable**: nada se borra, se anula con motivo.
- Solo se pueden pedir productos del **catálogo del contrato** (con buscador).

## 2. Quién ve qué

| Rol | Para quién | Menús que ve |
|---|---|---|
| Administrador | Administración de la plataforma | Todos |
| Encargado de Operaciones (ITO) | Revisa y tramita con la empresa | Inicio, Solicitud Obras, Solicitar cotización, Solicitudes, Expedientes, Catálogo |
| Solicitante Dirección de Obras | Personal de Operaciones, Aseo y Ornato, Edificios | Inicio, Solicitud Obras, Solicitudes |
| Solicitante | Otras direcciones (Dideco, etc.) | Inicio, Nueva solicitud, Solicitudes |
| Director de Obras | Aprueba | Inicio, Solicitudes, Expedientes, Bitácora |
| DAF | Control de pagos | Inicio, Expedientes, Bitácora |
| Alcalde | Solo mira | Inicio |

Todos tienen **Cambiar clave**. Una cuenta nueva queda "pendiente" hasta que el Administrador le asigne rol y unidad.

## 3. Cómo viaja una solicitud

### A. Otras direcciones (formulario normal)
1. El solicitante ingresa la solicitud → **pendiente**.
2. El **Director** la **aprueba** o **rechaza** (con motivo).
3. Aprobada, el **ITO** descarga la hoja PDF y la envía a la empresa → **enviada**.
4. Llega el material: el ITO registra la(s) **guía(s) de despacho** → **recibida**.
5. El ITO registra la **factura**, que se descuenta del convenio → **facturada**.
6. El ITO **cierra el expediente** → **cerrada**.

### B. Dirección de Obras (Solicitud Obras)
1. El usuario de Obras ingresa la solicitud → **pendiente**.
2. El **ITO** la revisa y da su **V°B°** (→ **visada**) o la rechaza con motivo.
3. El **Director** aprueba o rechaza.
4. Desde ahí sigue igual que A (enviada, recibida, facturada, cerrada).

Si la crea el propio ITO, entra directo como **visada**.
El Director no puede aprobar una solicitud de Obras que el ITO no visó.

### C. Producto fuera de catálogo (especial)
Se marca "fuera de catálogo" en el formulario normal. Requiere las justificaciones de la Unidad Jurídica y de la DAF (Manual, punto 10) y en el expediente se registran las cotizaciones, el decreto y la orden de compra. *(Esta vía está en revisión; ver pendientes al final.)*

## 4. Manual paso a paso

### Solicitante de otra dirección — "Nueva solicitud"
1. Si tienes el Formulario Único en PDF editable, cárgalo y se autocompleta (los materiales no).
2. Completa unidad, responsable, ubicación, descripción y fundamento.
3. **Materiales:** escribe en el buscador y elige el producto de la lista; indica la cantidad y pulsa **+ Agregar**. Solo se aceptan productos del catálogo.
4. Marca los respaldos que tengas (fotos, informe técnico, presupuesto) y adjunta los archivos.
5. Pulsa **Ingresar solicitud**. Sigue su estado en **Solicitudes**.

### Usuario de la Dirección de Obras — "Solicitud Obras"
1. La **Dirección responsable** viene fija; elige la **Unidad** (Operaciones, Aseo y Ornato o Edificios).
2. Indica responsable, ubicación de uso y motivo.
3. Agrega los materiales con el buscador y pulsa **Ingresar solicitud**.
4. Si el ITO la rechaza, verás el **motivo** en Solicitudes.

### Productos que no están en el catálogo — "Cotización Obras" (solo Dirección de Obras)
Las demás direcciones siguen con el procedimiento anterior.
1. **Preparar (usuario de Obras):** entra a **Cotización Obras → Nueva solicitud de cotización**. Puede **subir el formulario de cotización ya completado en PDF** (se descarga en blanco desde esa misma pantalla, o está en `Documentacion/Formulario-Cotizacion-Obras.pdf`): trae solo lo necesario, es decir la unidad, el responsable, la ubicación, el motivo y hasta 15 productos con cantidad, unidad de medida y **valor neto** (el precio unitario sin IVA, que completa el proveedor). El sistema lee todo solo; también se pueden escribir a mano. El lugar de entrega es siempre Avenida Estación 344, Doñihue.
2. **Cotizaciones externas (usuario de Obras):** en la misma pantalla adjunta las **2 cotizaciones de los proveedores externos** (ferretería local o cadena): proveedor, N° y fecha, el **precio unitario neto de cada producto** y su PDF. Si el proveedor respondió en el mismo formulario de cotización, con **"cargar los precios desde el formulario"** el sistema lee el valor neto de cada producto (se calza por el nombre del producto o, si cambió, por la posición, y avisa); también se pueden escribir a mano. Al pulsar **Guardar y enviar al ITO** queda con número CT-AAAA-NNN y le llega al ITO, que ve el expediente.
3. **Emitir (ITO):** solo con las 2 externas completas, el ITO pulsa **Emitir y descargar PDF**. El sistema arma el PDF de cotización con los productos, cantidades y unidades, **firmado por el ITO**, para pedir la cotización al proveedor del contrato (Importadora Hevia por defecto). Queda registrada la **fecha de envío** y los productos ya no se pueden modificar. Se puede descargar el mismo formato para otros proveedores cambiando solo el nombre.
4. **Cotización de Hevia (ITO):** cuando Hevia responde, el ITO la sube en la tarjeta **Proveedor del contrato**: N° y fecha, el precio unitario neto de cada producto (a mano o cargándolos desde el formulario que Hevia completó) y el PDF.
5. **Comparar:** el sistema muestra producto por producto el precio de cada proveedor, el total, cuál es el más conveniente y cuánto se aleja el proveedor del contrato de la mejor cotización externa. Queda como respaldo de que el precio es el más conveniente.
6. **Crear la solicitud especial:** con las 3 cotizaciones completas aparece **Crear solicitud especial**. Nace una solicitud de Obras con esos productos y los precios del proveedor del contrato; sigue el recorrido normal (V°B° del ITO, aprobación del Director, hoja a la ferretería, guías y factura) y la factura se **descuenta del convenio**. En su expediente quedan las 3 cotizaciones.

### Carpeta de cotizaciones, borrador y memoria
- **Carpeta:** **Cotización Obras** lista todas las solicitudes de cotización con buscador, filtro por estado (*en preparación, por emitir, cotizando, completa, solicitud creada*), orden por columnas y una columna **Cotizaciones** con el avance ("2 de 3 · falta proveedor del contrato").
- **Borrador privado:** al crear una solicitud de cotización usa **Guardar borrador**: queda *en preparación*, solo la ves tú y **no se avisa al ITO**. Puedes dejarla con una sola cotización externa, cerrarla y volver más tarde (ábrela desde la carpeta y pulsa **Seguir editando**) hasta completar los productos y las 2 cotizaciones externas. Entonces pulsa **Enviar**.
- **PDF original de cada cotización (obligatorio):** en cada una de las 3 cotizaciones (Hevia y las 2 externas) hay que adjuntar el PDF que emitió el proveedor. Sin los 3 originales el ITO no puede enviar al Director. El Director los ve con enlace al evaluar y, aprobada la compra, quedan fijos en el expediente como respaldo de los montos (no se pueden cambiar ni borrar). Rige para las cotizaciones creadas desde esta actualización.
- **Cotización de Hevia:** solo la registra el ITO (cuando el proveedor del contrato responde). Quien hizo la solicitud sube las 2 externas.
- **Flete:** las cotizaciones externas tienen un campo **Flete neto (si lo cobra aparte)**. El de Hevia va incluido. La comparación usa productos + flete, para que sea justa.
- **Evaluación del Director:** con las 3 cotizaciones completas, el ITO pulsa **Enviar al Director**. El sistema solo **compara** (no hay margen ni tope): el Director revisa el cuadro y decide **Aprobar compra a Hevia**, **Devolver al ITO** (con motivo, para corregir o completar) o **Rechazar** (con motivo). La campana le avisa cuántas cotizaciones tiene por evaluar.
- **Orden de compra:** al aprobar, el sistema genera la **orden de compra** (OC-AAAA-NNN) para Hevia a nombre de la unidad que pidió la cotización y crea su solicitud **ya aprobada**, con los precios de Hevia. Se descarga como PDF (con las firmas del ITO y del Director) desde la cotización y desde el expediente; siguen la guía de despacho y la factura, que se descuenta del convenio.
- **Memoria de cotización (PDF):** con las 3 cotizaciones completas, **Descargar memoria de cotización** genera un PDF con los proveedores, el cuadro comparativo producto por producto, la cotización de menor valor, el proveedor seleccionado y la firma del ITO. Se descarga desde la cotización y desde el expediente de la solicitud que nace de ella.
- Requiere correr en Supabase `Documentacion/cotizaciones-borrador.sql` y `Documentacion/cotizaciones-evaluacion.sql`.

### Devolver una solicitud para corregirla (Dirección de Obras)
Antes de que el Director la apruebe se puede **Devolver** una solicitud de Obras, con un motivo obligatorio (por ejemplo, para cambiar una cantidad o agregar un producto). **Vuelve a la persona anterior del recorrido**:
- Si la devuelve el **Director** (solicitud visada), vuelve al **ITO**. El ITO la corrige con **Corregir y reenviar** (queda *visada* y pasa de nuevo al Director) o la pasa al solicitante con **Devolver al solicitante** (con su propio motivo).
- Si la devuelve el **ITO** (pendiente o visada), vuelve a **quien hizo la solicitud**. El usuario de Obras la abre con **Corregir y reenviar**, cambia lo que haga falta y guarda: vuelve a *pendiente* para la revisión del ITO.
- El motivo se ve en Solicitudes y queda en la bitácora con a quién volvió. La campana avisa a quien debe corregir.
- No se devuelven las ya aprobadas ni las que nacen de una Cotización Obras (esas se rechazan si hay que rehacerlas).
- Requiere correr una vez `Documentacion/devolver-solicitud.sql` en Supabase (si ya lo habías corrido, vuelve a correrlo: se actualiza).

### ITO — revisar y tramitar
- **Revisar:** en **Solicitudes**, las de Obras en *pendiente* tienen **Ver**, **Dar V°B°** y **Rechazar** (el rechazo pide motivo).
- **Expedientes → Abrir** una solicitud aprobada:
  - **Descargar hoja de solicitud (PDF)** y enviarla a la empresa → **Marcar como enviada**. La hoja trae cada producto con su cantidad, **valor unitario neto** y subtotal por ítem, y al final el **total neto, IVA y total estimado** según el precio de cada artículo en el Catálogo. El valor final se verifica con la guía de despacho y la factura.
  - Al llegar el material: **Registrar guía de despacho** (N°, fechas, neto, IVA, bruto, adjunto). Puede haber varias → **Marcar material recibido**.
  - **Registrar factura** (N°, fecha, montos, fecha de pago, adjunto). Se descuenta del convenio.
  - **Nota de crédito** si corresponde y **Cerrar expediente**.
  - Un documento mal ingresado no se borra: se **anula** con motivo y el convenio se revierte solo.
- **Solicitar cotización:** genera un PDF para pedir precio de productos que no están en el catálogo (no se guarda en el sistema).
- **Catálogo:** agregar y editar artículos. Cada artículo tiene su **precio unitario neto** (el del contrato); solo el Administrador lo modifica. Un producto sin precio aparece con "—" en la hoja y no suma al total.

### Director de Obras
- **Solicitudes:** la columna **Monto estimado** muestra el total con IVA de cada solicitud según el listado de precios (el precio de cada producto queda guardado al momento de pedir, así que no cambia si después se corrige el catálogo). Verás **Aprobar** y **Rechazar** en las pendientes de otras direcciones y en las **visadas** de Obras. Usa **Ver** para revisar el detalle antes. El rechazo exige motivo.
- **Bitácora:** consulta quién hizo qué y cuándo.
- **Subrogancia (cuando sales):** el subrogante es otro usuario con rol Director de Obras (mismo menú y mismos flujos). En el menú **Subrogancia** lo eliges, pones (opcional) fecha de término y pulsas **Activar**. Mientras esté activa, lo que apruebe esa persona sale con su propia firma y el cargo **«Director de Obras Municipales (S)»**; la hoja y los flujos son los mismos. Al volver, **Desactivar**. Queda un historial. El Administrador carga la firma del subrogante en **Convenio / ferretería**.

### DAF y Alcalde
- DAF: consulta **Expedientes** y **Bitácora**. Alcalde: **Inicio**.

### Administrador
- **Usuarios:** asigna rol y unidad a cada persona.
- **Convenio / ferretería:** registra el convenio vigente (proveedor, tope). Más abajo están las tarjetas **Firma y timbre del Director** y **Firma del Encargado (ITO)**: elige la imagen (PNG o JPG, fondo blanco o transparente), pulsa **Guardar firma** y se comprime sola; **Eliminar firma** la quita. Ambas se estampan al pie de la hoja de solicitud (la del Director solo si la solicitud ya está aprobada); si falta una, queda su línea en blanco para firmar a mano.
- **Catálogo:** mantiene el listado de productos.

## 5. Pantalla Inicio
Tope anual, **solicitado (estimado)**, **comprometido (facturado)**, saldo disponible y % usado. Lo solicitado es lo **aprobado** por el Director (aprobada, enviada o recibida) que aún no tiene factura, con el precio de cada producto más IVA: baja el saldo apenas se aprueba. Las pendientes, visadas y rechazadas no se suman. Cuando se registra la factura, su valor real pasa a *comprometido* y reemplaza al estimado. Lo ven los roles que ven todas las solicitudes (Administrador, ITO, Director, DAF y Alcalde); consumo por unidad (haz clic en una barra para ver sus expedientes) y solicitudes por mes.

## 6. Avisos
- La **campana** del encabezado cuenta lo pendiente: el ITO ve las de Obras por revisar y las aprobadas por tramitar; el Director ve las que esperan su V°B°.
- Los **correos** se envían cuando está configurado (ver `notificaciones-email-setup.md`).

## 7. Bitácora
Registra el ingreso y cada cambio de estado de la solicitud (con el motivo del rechazo), y la creación, edición y anulación de guías, facturas y notas de crédito, más los reversos del convenio. La ven Administrador, Director y DAF. No se puede editar ni borrar.

## 8. Reglas a recordar
- Solo productos del catálogo del contrato; lo demás va como "fuera de catálogo".
- Nada se borra: se anula con motivo.
- El ITO registra montos y documentos; el Director solo aprueba.
- La hoja PDF se habilita solo cuando la solicitud está aprobada.

## 9. Problemas frecuentes
- **"Cuenta pendiente":** pide al Administrador que te asigne rol y unidad.
- **No encuentro un producto:** no está en el catálogo; usa "fuera de catálogo" o consulta al ITO.
- **La bitácora aparece vacía:** solo registra desde que se activó; se llena al ingresar solicitudes o documentos.
- **Un botón no hace nada o da error:** actualiza la página (Ctrl+F5) y revisa que el Administrador haya aplicado las últimas actualizaciones de la base de datos.

## Pendientes de definición
- Regla para productos fuera de catálogo (cotización, precio de referencia de mercado y tope del 10%): falta confirmar con las Bases Administrativas.
- Facturas que agrupen guías de varias solicitudes: hoy es una factura por solicitud.
