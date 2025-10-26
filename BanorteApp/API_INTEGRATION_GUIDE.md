# Guía de Integración de API - BanorteApp

## Resumen

La aplicación BanorteApp ahora está completamente integrada con la API Flask MySQL. Esta guía explica cómo funciona la integración y cómo configurarla.

---

## 📋 Cambios Implementados

### 1. **APIService.swift** - Capa de comunicación HTTP
- **Ubicación:** `/BanorteApp/APIService.swift`
- **Función:** Maneja todas las llamadas HTTP a la API backend
- **Endpoints implementados:**
  - `POST /login` - Autenticación de usuarios
  - `POST /historial/new` - Crear nuevo recibo
  - `PUT /historial/update/:id/:userId` - Actualizar recibo existente
  - `GET /historial/get/:userId` - Obtener historial del usuario
  - `GET /servicios/get` - Obtener lista de servicios
  - `GET /usuarios/:id/cuenta` - Obtener información de cuenta

### 2. **ReceiptModel.swift** - Modelo actualizado
- **Nuevos campos:**
  - `consumoId: Int?` - ID del registro en la base de datos
  - `status: Int` - Estado del recibo (0 = PENDIENTE, 1 = PAGADO)
  - `isPaid: Bool` - Computed property basado en status

### 3. **SessionManager.swift** - Gestión de sesión actualizada
- **Nuevas propiedades:**
  - `isLoading: Bool` - Estado de carga para UI
  - `errorMessage: String?` - Mensajes de error del API
  
- **User struct actualizado:**
  - `userId: Int` - ID del usuario en BD
  - `ciudadResidencia: String` - Ciudad del usuario
  - `saldoCuenta: Double` - Saldo de la cuenta
  - `numCuenta: Int` - Número de cuenta
  - `formattedBalance: String` - Saldo formateado
  - `maskedAccountNumber: String` - Número de cuenta enmascarado

### 4. **ServiceModel.swift** - Mapeo de servicios desde API
- Función `fromTipoServicio()` para mapear categorías de BD a app
- Función `fromAPIResponse()` para crear Service desde respuesta API
- Mapeo automático de iconos y colores basado en tipo de servicio

### 5. **Vistas Actualizadas**

#### **LoginView.swift**
- Muestra estado de carga durante login
- Muestra mensajes de error del API
- Deshabilita botón durante carga

#### **PagarView.swift**
- Carga servicios desde API al iniciar
- Muestra indicador de carga
- Fallback a servicios de muestra si falla
- Balance real del usuario en PaymentSheet

#### **PerfilView.swift**
- Muestra saldo real de la cuenta
- Muestra número de cuenta enmascarado
- Tap en tarjeta para actualizar saldo

#### **ReceiptEditView.swift**
- Validación de campos antes de guardar
- Integración con API para crear/actualizar recibos
- Conversión automática de formatos de fecha
- Indicador de carga durante guardado
- Mensajes de error descriptivos

---

## ⚙️ Configuración

### 1. Configurar URL del API

En `APIService.swift`, línea 16:

```swift
private let baseURL = "http://localhost:5000"
```

**Para desarrollo local:**
```swift
private let baseURL = "http://localhost:5000"
```

**Para desarrollo en dispositivo físico (con Mac en red local):**
```swift
private let baseURL = "http://192.168.1.X:5000"  // Reemplaza X con IP de tu Mac
```

**Para producción:**
```swift
private let baseURL = "https://tu-dominio.com"
```

### 2. Configurar Info.plist para HTTP (Desarrollo)

Si usas HTTP en desarrollo, agrega esto a `Info.plist`:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

⚠️ **Importante:** Quita esto en producción y usa HTTPS

### 3. Ejecutar el API Backend

```bash
cd api-banorte
python api.py
```

El servidor debe estar corriendo en `http://localhost:5000`

---

## 🔄 Flujo de Datos

### Login
```
Usuario ingresa email/password
    ↓
LoginView → SessionManager.login()
    ↓
APIService.login() → POST /login
    ↓
API valida credenciales en BD
    ↓
Retorna datos de usuario + cuenta
    ↓
SessionManager guarda en UserDefaults
    ↓
App navega a ContentView
```

### Guardar Recibo
```
Usuario escanea recibo
    ↓
Gemini extrae datos
    ↓
Usuario edita/confirma datos
    ↓
ReceiptEditView valida campos
    ↓
APIService.createReceipt() → POST /historial/new
    ↓
API inserta en historial_consumo
    ↓
Retorna consumo_id
    ↓
Receipt.consumoId = consumo_id
    ↓
Guarda localmente en SwiftData
```

### Actualizar Recibo
```
Usuario edita recibo existente
    ↓
ReceiptEditView valida campos
    ↓
APIService.updateReceipt() → PUT /historial/update/:id/:userId
    ↓
API actualiza en BD
    ↓
Actualiza localmente en SwiftData
```

### Cargar Servicios
```
PagarView aparece
    ↓
APIService.getServices() → GET /servicios/get
    ↓
API retorna lista de servicio_urbano
    ↓
Service.fromAPIResponse() mapea a modelo local
    ↓
Muestra lista en UI
```

---

## 🗂️ Mapeo de Datos

### Base de Datos → App

#### historial_consumo
```
fecha_inicio     → cutoffDate
fecha_fin        → dueDate
monto_recibo     → totalAmount
cantidad_consumo → consumptionAmount
unidad_consumo   → consumptionUnit
proveedor        → company
numero_servicio  → serviceNumber
status           → status (0=PENDIENTE, 1=PAGADO)
consumo_id       → consumoId
```

#### usuarios + cuenta_banorte
```
id_usuario       → userId
nombre           → name
email            → email
ciudad_residencia → ciudadResidencia
saldo_cuenta     → saldoCuenta
num_cuenta       → numCuenta
```

#### servicio_urbano
```
servicio_id       → servicioId
tipo_servicio     → category (mapeado)
proveedor_servicio → name
unidad_consumo    → (no usado en app actualmente)
```

### Formato de Fechas

**App (Display):** `"dd MMM yy"` (ej. "25 Oct 24")  
**API (BD):** `"yyyy-MM-dd"` (ej. "2024-10-25")

La conversión se hace automáticamente en `ReceiptEditView`.

---

## 🧪 Pruebas

### 1. Probar Login

**Credenciales de prueba (de tu BD):**
- Email: `bruno.zabala@example.com`
- Password: `password123`

### 2. Probar Creación de Recibo

1. Iniciar sesión
2. Ir a Scanner
3. Escanear o crear recibo manualmente
4. Completar todos los campos
5. Presionar "Guardar"
6. Verificar en BD que se creó en `historial_consumo`

### 3. Probar Actualización de Recibo

1. Abrir un recibo existente
2. Editar algún campo
3. Presionar "Guardar"
4. Verificar en BD que se actualizó

### 4. Probar Servicios

1. Ir a "Pagar"
2. Verificar que cargue servicios de la BD
3. Filtrar por categorías
4. Buscar por nombre

### 5. Probar Balance

1. Verificar que se muestre el saldo correcto en Perfil
2. Tap en tarjeta para actualizar
3. Verificar que también aparezca en PaymentSheet

---

## ⚠️ Manejo de Errores

### Errores Comunes

**1. "Error al iniciar sesión"**
- Verifica que el API esté corriendo
- Verifica la URL en `APIService.swift`
- Verifica que las credenciales existan en BD

**2. "Error al cargar servicios"**
- La app usa servicios de muestra como fallback
- Verifica conexión al API

**3. "Error al guardar recibo"**
- Verifica que todos los campos estén llenos
- Verifica que el usuario tenga `userId` válido
- Revisa logs del API para más detalles

**4. "invalid response"**
- Verifica que el API retorne JSON válido
- Verifica que la estructura de respuesta coincida con los modelos

---

## 📱 Notas de Desarrollo

### Persistencia Local vs Remota

La app usa **doble persistencia**:
- **SwiftData (Local):** Para acceso offline y velocidad
- **MySQL (Remoto):** Para sincronización y análisis

Cuando guardas un recibo:
1. Se valida y envía al API
2. Se recibe el `consumo_id` de la BD
3. Se guarda localmente en SwiftData con ese ID

### Status de Pago

El campo `status` permite:
- `0` = PENDIENTE - Recibo no pagado
- `1` = PAGADO - Recibo ya pagado

Esto se puede usar con Gemini para:
- Solo analizar recibos pendientes
- Calcular total de deuda pendiente
- Dar recomendaciones basadas en pagos atrasados

### Actualización de Balance

El balance se puede refrescar:
- Al hacer login
- Haciendo tap en la tarjeta en Perfil
- Llamando `session.refreshUserAccount()`

---

## 🚀 Próximos Pasos

### Funcionalidades Sugeridas

1. **Sync de Recibos**
   - Cargar recibos existentes del usuario desde BD
   - Sincronizar recibos locales que no tienen `consumoId`

2. **Actualizar Status de Pago**
   - Agregar toggle en lista de recibos
   - Permitir marcar como pagado

3. **Dashboard Real**
   - Usar datos de `historial_consumo` para calcular gastos
   - Mostrar estadísticas reales vs hardcoded

4. **Integración con Gemini**
   - Pasar recibos pendientes al analizar
   - Usar `status` para filtrar

5. **Notificaciones**
   - Alertas de vencimiento basadas en `dueDate`
   - Recordatorios de recibos pendientes

---

## 🔐 Seguridad

### Consideraciones Importantes

1. **Passwords en BD**
   - ⚠️ Actualmente en texto plano
   - ✅ Implementar bcrypt en producción

2. **HTTPS**
   - ⚠️ Usar HTTPS en producción
   - ✅ Obtener certificado SSL

3. **Autenticación**
   - ⚠️ Implementar JWT tokens
   - ✅ Agregar refresh tokens
   - ✅ Implementar logout en servidor

4. **Validación**
   - ✅ La app valida campos antes de enviar
   - ✅ El API usa prepared statements (SQL injection safe)

---

## 📞 Soporte

Para problemas o preguntas:
1. Revisa los logs en Xcode
2. Revisa los logs del API Flask
3. Verifica la estructura de datos en BD

**Logs útiles:**
```swift
// En Xcode Console
print("✅ Login successful")  // Login exitoso
print("🚪 User logged out")   // Logout exitoso
```

---

## ✅ Checklist de Integración

- [x] APIService creado con todos los endpoints
- [x] Modelos actualizados (Receipt, User, Service)
- [x] SessionManager integrado con API
- [x] Login funcional con API
- [x] Servicios cargados desde BD
- [x] Balance real mostrado en app
- [x] Creación de recibos vía API
- [x] Actualización de recibos vía API
- [x] Validación de campos
- [x] Manejo de errores
- [x] Estados de carga en UI
- [x] Documentación completa

**¡La integración está completa y lista para usar!** 🎉

