# Sistema de Clasificación Automática de Recibos

## Resumen de Implementación

Se ha implementado un sistema de clasificación automática de recibos que detecta diferentes tipos de servicios (luz, agua, gas, internet, teléfono) usando análisis de palabras clave y patrones regex específicos.

## Características Implementadas

### 1. Clasificación Automática de Tipos
El sistema ahora puede clasificar automáticamente 5 tipos de recibos:
- **Electricidad** (CFE)
- **Agua** (SADM, Servicios de Agua)
- **Gas** (Naturgy, Gas Natural)
- **Internet** (Telmex, Totalplay, Izzi)
- **Teléfono** (Telcel, Movistar, AT&T)

### 2. Sistema de Confianza
- Cada recibo clasificado tiene un score de confianza (0.0 - 1.0)
- Se calcula basado en el número de palabras clave encontradas
- Si la confianza es < 70%, se muestra un indicador de advertencia

### 3. Patrones Específicos por Tipo
Cada tipo de recibo utiliza patrones regex optimizados para:
- Total a pagar
- Consumo (cantidad y unidad)
- Fechas de vencimiento
- Número de servicio

### 4. Validación de Datos
El sistema valida que:
- Los montos estén en un rango razonable (< $100,000)
- El consumo sea coherente según el tipo:
  - Electricidad: 10 - 5,000 kWh
  - Agua: 1 - 1,000 m³
  - Gas: 1 - 1,000 m³

### 5. UI Mejorada
- Íconos y colores específicos por tipo de recibo
- Indicador visual de confianza (estrellas + porcentaje)
- Posibilidad de editar el tipo manualmente
- Advertencia visible si los datos necesitan verificación

## Archivos Modificados

### Core Models
- `ReceiptModel.swift`: 
  - Enum `ReceiptType` con 6 tipos
  - Campos `type` y `confidence` agregados al struct `Receipt`
  - Íconos y colores por tipo

### Scanner Logic
- `ReceiptScannerView.swift`:
  - Función `classifyReceiptType()` - clasificación basada en palabras clave
  - Función `getPatterns()` - patrones específicos por tipo
  - Función `validateExtraction()` - validación de datos
  - Funciones auxiliares `detectCompany()` y `detectUnit()`
  - `ReceiptCardView` actualizado con íconos de tipo

### UI Views
- `ReceiptDetailView.swift`:
  - Sección visual del tipo detectado con confianza
  - Preview actualizado

- `ReceiptEditView.swift`:
  - Picker para cambiar el tipo manualmente
  - Ajuste de confianza al cambiar tipo
  - Preview actualizado

- `SavedReceiptDetailView.swift`:
  - Misma sección visual de tipo y confianza
  - Preview actualizado

## Cómo Funciona la Clasificación

### Paso 1: Escaneo de Palabras Clave
```swift
// Ejemplo para recibos de electricidad
let electricityKeywords = [
    "CFE", "COMISIÓN FEDERAL", "ELECTRICIDAD", 
    "KWH", "ENERGÍA", "WATTS", "KILOWATT"
]
```

### Paso 2: Cálculo de Score
- Cada palabra clave encontrada suma 1 punto
- La confianza se calcula: `min(score / 3.0, 1.0)`
- Ejemplo: 3+ palabras clave = 100% de confianza

### Paso 3: Selección de Patrones
Una vez clasificado el tipo, se usan patrones regex específicos:
```swift
case .water:
    patterns.consumption = [
        "CONSUMO[\\s:]+([0-9,]+)[\\s]*(M³|m³)",
        "METROS CUBICOS[\\s:]+([0-9,]+)",
        "AGUA[\\s:]+([0-9,]+)[\\s]*(M³|m³)"
    ]
    patterns.unit = "m³"
```

### Paso 4: Validación
Antes de guardar, se valida que:
- Exista un monto total válido
- El consumo esté en rangos razonables
- Los datos sean coherentes con el tipo

## Cómo Mejorar el Sistema

### Opción A: Agregar Más Palabras Clave
Edita la función `classifyReceiptType()` en `ReceiptScannerView.swift`:
```swift
let electricityKeywords = [
    // ... existentes
    "NUEVA_PALABRA_CLAVE",
    "OTRA_VARIANTE"
]
```

### Opción B: Agregar Nuevos Patrones
Edita la función `getPatterns()`:
```swift
case .electricity:
    return ReceiptPatterns(
        total: [
            // ... patrones existentes
            "NUEVO_PATRON[\\s:]+\\$?([0-9,]+)"
        ],
        // ...
    )
```

### Opción C: Ajustar Rangos de Validación
Edita la función `validateExtraction()`:
```swift
case .electricity:
    if consumptionValue < 10 || consumptionValue > 5000 {
        return false  // Ajustar estos valores
    }
```

### Opción D: Agregar Nuevo Tipo de Recibo
1. Agregar caso al enum `ReceiptType` en `ReceiptModel.swift`
2. Agregar palabras clave en `classifyReceiptType()`
3. Agregar patrones en `getPatterns()`
4. Agregar validación en `validateExtraction()`
5. Agregar detección de compañía en `detectCompany()`

## Próximos Pasos Sugeridos

### A Corto Plazo
1. Recopilar recibos reales y probar el sistema
2. Ajustar patrones según los resultados
3. Agregar más variantes de nombres de compañías

### A Medio Plazo
1. Implementar `VNDocumentCameraViewController` para mejor captura
2. Agregar análisis de layout (detectar posición de campos)
3. Guardar estadísticas de precisión por tipo

### A Largo Plazo
1. Entrenar modelo Core ML personalizado
2. Implementar aprendizaje incremental
3. OCR mejorado con preprocesamiento de imagen

## Conceptos Clave

### ¿Por qué Clasificación basada en Keywords?
- **Rápido**: No requiere ML pesado
- **Interpretable**: Fácil de depurar
- **Extensible**: Agregar palabras clave es simple
- **Sin datos de entrenamiento**: Funciona desde el primer momento

### ¿Cuándo pasar a ML?
Considera usar Core ML cuando:
- Tengas 500+ recibos etiquetados por tipo
- La precisión con keywords sea < 85%
- Necesites detectar recibos similares (ej: varias compañías de gas)
- Quieras detectar información por posición, no solo texto

## Recursos de Aprendizaje

### Para Mejorar Patrones Regex
- [RegEx101](https://regex101.com/) - Probador de regex en tiempo real
- [NSRegularExpression](https://developer.apple.com/documentation/foundation/nsregularexpression)

### Para Avanzar a ML
- [Create ML](https://developer.apple.com/documentation/createml)
- [Vision Framework](https://developer.apple.com/documentation/vision)
- [Core ML](https://developer.apple.com/documentation/coreml)

## Problemas Comunes y Soluciones

### Problema: No detecta un recibo
**Solución**: Agregar las palabras clave del recibo a `classifyReceiptType()`

### Problema: Detecta el tipo incorrecto
**Solución**: Las palabras clave pueden estar presentes en ambos tipos. Hacer las palabras clave más específicas o agregar peso a ciertas palabras.

### Problema: No extrae ciertos campos
**Solución**: Agregar más patrones regex en `getPatterns()` para ese tipo específico.

### Problema: OCR no lee bien el texto
**Solución**: 
- Mejorar iluminación al escanear
- Asegurar que el recibo esté plano
- Implementar preprocesamiento de imagen (contraste, rotación)
- Considerar usar `VNDocumentCameraViewController`

---

**Implementado por**: Cursor AI Assistant  
**Fecha**: 25 de Octubre, 2025  
**Versión**: 1.0

