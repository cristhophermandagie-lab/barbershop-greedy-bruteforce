
# RELASI DATABASE BARBERSHOP

```mermaid
flowchart TB
    C["CUSTOMERS<br/>1 - Andi<br/>2 - Budi<br/>"]

    S["SERVICES<br/>1 - Haircut (35000)<br/>2 - Haircut + Wash (50000)"]

    E["EMPLOYEES<br/>1 - Raka<br/>2 - Doni"]

    B["BOOKINGS<br/>1 - Andi - Haircut - Raka<br/>2 - Budi - Haircut + Wash - Doni<br/>"]

    C --> B
    S --> B
    E --> B
```
