# Credenciales - Ecosistema CajaTacna

## Password global: `202610`

---

## Admin Web
https://cajatacnaadminweb-five.vercel.app

| Código | Email | Rol | Password |
|--------|-------|-----|----------|
| ADM-001 | admin@fieldiq.pe | admin | 202610 |

---

## App Ventas (Asesores)
Login con **código de empleado** o **email**

| Código | Email | Nombre | Password |
|--------|-------|--------|----------|
| ASE-001 | jessica.quispe@fieldiq.pe | Jessica Quispe Huanca | 202610 |
| ASE-002 | mario.ccanto@fieldiq.pe | Mario Ccanto Paucar | 202610 |
| ASE-003 | lucia.palomino@fieldiq.pe | Lucía Palomino Ríos | 202610 |
| ASE-004 | david.asto@fieldiq.pe | David Asto Huamán | 202610 |

---

## App Cliente (Banca Móvil)
Login con **DNI** o **número de tarjeta**

### Casos 1-30 (@cajatacna.pe)
| # | DNI | Email | Password |
|---|-----|-------|----------|
| 1 | 40118120 | anaximandro.quispe@cajatacna.pe | 202610 |
| 2 | 41223341 | eulalia.mamani@cajatacna.pe | 202610 |
| 3 | 42330336 | teofilo.huaman@cajatacna.pe | 202610 |
| 4 | 43440349 | casandra.flores@cajatacna.pe | 202610 |
| 5 | 40556071 | demostenes.rojas@cajatacna.pe | 202610 |
| 6 | 41669066 | hipatia.condori@cajatacna.pe | 202610 |
| 7 | 43773379 | anibal.vargas@cajatacna.pe | 202610 |
| 8 | 40886086 | penelope.apaza@cajatacna.pe | 202610 |
| 9 | 41990091 | heraclito.ccahua@cajatacna.pe | 202610 |
| 10 | 43003039 | cleopatra.soto@cajatacna.pe | 202610 |
| 11 | 40110010 | esquilo.ramos@cajatacna.pe | 202610 |
| 12 | 41226021 | ariadna.quispe@cajatacna.pe | 202610 |
| 13 | 43336033 | sofocles.huanca@cajatacna.pe | 202610 |
| 14 | 40550055 | casiopea.torres@cajatacna.pe | 202610 |
| 15 | 41669166 | aristofanes.cruz@cajatacna.pe | 202610 |
| 16 | 43880088 | calipso.mendoza@cajatacna.pe | 202610 |
| 17 | 40119019 | demetrio.quispe@cajatacna.pe | 202610 |
| 18 | 41226126 | antigona.flores@cajatacna.pe | 202610 |
| 19 | 43339033 | pitagoras.rojas@cajatacna.pe | 202610 |
| 20 | 40556056 | berenice.apaza@cajatacna.pe | 202610 |
| 21 | 43889089 | anaxagoras.huaman@cajatacna.pe | 202610 |
| 22 | 41003001 | climene.vargas@cajatacna.pe | 202610 |
| 23 | 40115011 | epaminondas.soto@cajatacna.pe | 202610 |
| 24 | 41336036 | lisistrata.ramos@cajatacna.pe | 202610 |
| 25 | 41552052 | filoctetes.cruz@cajatacna.pe | 202610 |
| 26 | 41888088 | calirroe.mendoza@cajatacna.pe | 202610 |
| 27 | 42220022 | tucidides.quispe@cajatacna.pe | 202610 |
| 28 | 43337037 | aquiles.mamani@cajatacna.pe | 202610 |
| 29 | 41884084 | medea.apaza@cajatacna.pe | 202610 |
| 30 | 43334034 | esquines.rojas@cajatacna.pe | 202610 |

### Clientes Demo (@gmail.com)
| DNI | Email | Password |
|-----|-------|----------|
| 12345678 | rosa.condori@gmail.com | 202610 |
| 23456789 | juan.huanca@gmail.com | 202610 |
| 34567890 | maria.paucar@gmail.com | 202610 |
| 45678901 | pedro.asto@gmail.com | 202610 |
| 56789012 | luz.ccari@gmail.com | 202610 |
| 67890123 | efrain.ramos@gmail.com | 202610 |
| 78901234 | flora.ayala@gmail.com | 202610 |
| 89012345 | clemente.yali@gmail.com | 202610 |
| 90123456 | elvira.sulca@gmail.com | 202610 |
| 01234567 | wilmer.ore@gmail.com | 202610 |
| 11223344 | nelly.zuniga@gmail.com | 202610 |
| 22334455 | santos.meza@gmail.com | 202610 |
| 33445566 | olinda.taipe@gmail.com | 202610 |
| 44556677 | teofilo.ccente@gmail.com | 202610 |
| 55667788 | maxima.rojas@gmail.com | 202610 |
| 66778899 | victor.huari@gmail.com | 202610 |
| 77889900 | gladys.pumacayo@gmail.com | 202610 |
| 88990011 | cirilo.chavez@gmail.com | 202610 |
| 99001122 | hermelinda.llanos@gmail.com | 202610 |
| 00112233 | agustin.salcedo@gmail.com | 202610 |

---

## Build con variables de entorno (opcional)
Para sobreescribir las credenciales de Supabase en build:
```bash
flutter build web --dart-define=SUPABASE_URL=https://<proyecto>.supabase.co --dart-define=SUPABASE_ANON_KEY=<key>
```
Las apps usan `AppConfig` que lee de `String.fromEnvironment` con fallback a los valores hardcodeados.

## Supabase
- URL: https://nvzaykkcnhyyxqxzryhg.supabase.co
- Anon Key: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im52emF5a2tjbmh5eXhxeHpyeWhnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzk5OTUxMjIsImV4cCI6MjA5NTU3MTEyMn0.4L_zTZswWIpRL0BqfWjpW2KjhaPF35aCde6zYm5rSrk`
- Project Ref: `nvzaykkcnhyyxqxzryhg`
- Management API: `POST https://api.supabase.com/v1/projects/nvzaykkcnhyyxqxzryhg/database/query`
  - Body: `{"query": "SQL statements here"}`
  - Header: `Authorization: Bearer <PAT>`

### Personal Access Token (PAT)
- **Token**: `(rotar desde Supabase Dashboard → Account → Access Tokens)`
- **Created**: Supabase Dashboard → Account → Access Tokens
- **Uso**: Ejecutar SQL multi‑statement via Management API (bypassea limitación del Dashboard SQL Editor que no soporta `DO $$` ni PL/pgSQL con `;` internos)
- **Respaldar**: Copiar a gestor de contraseñas. No está almacenado en ningún archivo del proyecto.
- **Rotación recomendada**: Cada 90 días o si se sospecha exposición

### Service Role Key
- La `service_role` key del proyecto puede rotarse desde:
  `https://supabase.com/dashboard/project/nvzaykkcnhyyxqxzryhg/settings/api`
- **No almacenada en el código** (solo se usa en entornos seguros como migrations)
