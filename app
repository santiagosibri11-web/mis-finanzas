<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mi Control de Dinero</title>
    <style>
        body { font-family: Arial, sans-serif; background-color: #f4f6f8; margin: 0; padding: 20px; }
        .card { background: white; padding: 20px; border-radius: 12px; margin-bottom: 20px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
        h2 { margin-top: 0; color: #333; }
        .titulo-cuenta { cursor: pointer; user-select: none; color: #1976d2; display: flex; justify-content: space-between; align-items: center; }
        .titulo-cuenta:hover { color: #1565c0; }
        .balance { font-size: 24px; font-weight: bold; color: #2e7d32; margin: 10px 0; }
        input, button { width: 100%; padding: 12px; margin: 6px 0; border: 1px solid #ccc; border-radius: 6px; box-sizing: border-box; }
        
        .grid-botones { display: flex; gap: 10px; margin-top: 5px; }
        .btn-ingreso { background-color: #2e7d32; color: white; font-weight: bold; border: none; cursor: pointer; flex: 1; }
        .btn-gasto { background-color: #d32f2f; color: white; font-weight: bold; border: none; cursor: pointer; flex: 1; }
        .btn-crear { background-color: #1976d2; color: white; font-weight: bold; border: none; cursor: pointer; }
        .btn-eliminar { background-color: #757575; color: white; border: none; cursor: pointer; font-size: 12px; padding: 6px; margin-top: 15px; }
        
        .historial-contenedor { display: none; margin-top: 15px; border-top: 1px dashed #ccc; padding-top: 10px; }
        ul { list-style-type: none; padding: 0; margin: 0; }
        li { padding: 8px 0; border-bottom: 1px solid #eee; display: flex; justify-content: space-between; font-size: 14px; }
        .gasto-texto { color: #d32f2f; }
        .ingreso-texto { color: #2e7d32; }
    </style>
</head>
<body>

    <div class="card">
        <h2>Crear Nueva Cuenta</h2>
        <input type="text" id="nombre-nueva-cuenta" placeholder="Nombre de la cuenta (ej. Casa, Universidad)">
        <button class="btn-crear" onclick="crearCuenta()">Crear Cuenta</button>
    </div>

    <div id="contenedor-cuentas"></div>

    <script>
        let datos = JSON.parse(localStorage.getItem('finanzas_plegables')) || {};

        function actualizarUI() {
            const contenedor = document.getElementById('contenedor-cuentas');
            contenedor.innerHTML = '';

            Object.keys(datos).forEach(nombreCuenta => {
                const cuenta = datos[nombreCuenta];

                const card = document.createElement('div');
                card.className = 'card';
                card.innerHTML = `
                    <h2 class="titulo-cuenta" onclick="toggleHistorial('${nombreCuenta}')">
                        📁 ${nombreCuenta} <span style="font-size: 14px;">👇 Ver Historial</span>
                    </h2>
                    <div class="balance">Saldo: $${cuenta.saldo.toFixed(2)}</div>
                    
                    <input type="number" id="monto-${nombreCuenta}" placeholder="Monto ($)">
                    <input type="text" id="concepto-${nombreCuenta}" placeholder="Concepto (ej. Pago, Compra)">
                    
                    <div class="grid-botones">
                        <button class="btn-ingreso" onclick="registrar('${nombreCuenta}', 'ingreso')">+ Ingreso</button>
                        <button class="btn-gasto" onclick="registrar('${nombreCuenta}', 'gasto')">- Gasto</button>
                    </div>

                    <div id="historial-${nombreCuenta}" class="historial-contenedor">
                        <strong>Historial de movimientos:</strong>
                        <ul id="lista-${nombreCuenta}"></ul>
                    </div>

                    <button class="btn-eliminar" onclick="eliminarCuenta('${nombreCuenta}')">Eliminar esta cuenta</button>
                `;
                contenedor.appendChild(card);

                const ul = document.getElementById(`lista-${nombreCuenta}`);
                if (cuenta.historial.length === 0) {
                    ul.innerHTML = '<li style="color:#888;">Sin movimientos registrados</li>';
                } else {
                    cuenta.historial.slice(-10).reverse().forEach(item => {
                        const li = document.createElement('li');
                        li.className = item.tipo === 'ingreso' ? 'ingreso-texto' : 'gasto-texto';
                        li.innerText = `${item.concepto}: ${item.tipo === 'ingreso' ? '+' : '-'}$${item.monto.toFixed(2)}`;
                        ul.appendChild(li);
                    });
                }
            });

            localStorage.setItem('finanzas_plegables', JSON.stringify(datos));
        }

        function toggleHistorial(nombreCuenta) {
            const el = document.getElementById(`historial-${nombreCuenta}`);
            if (el.style.display === 'block') {
                el.style.display = 'none';
            } else {
                el.style.display = 'block';
            }
        }

        function crearCuenta() {
            const nombre = document.getElementById('nombre-nueva-cuenta').value.trim();
            if (!nombre) return alert('Escribe un nombre para la cuenta');
            if (datos[nombre]) return alert('Esa cuenta ya existe');

            datos[nombre] = { saldo: 0, historial: [] };
            document.getElementById('nombre-nueva-cuenta').value = '';
            actualizarUI();
        }

        function registrar(nombreCuenta, tipo) {
            const inputMonto = document.getElementById(`monto-${nombreCuenta}`);
            const inputConcepto = document.getElementById(`concepto-${nombreCuenta}`);

            const monto = parseFloat(inputMonto.value);
            const concepto = inputConcepto.value.trim() || 'Sin concepto';

            if (isNaN(monto) || monto <= 0) return alert('Ingresa un monto válido');

            if (tipo === 'ingreso') {
                datos[nombreCuenta].saldo += monto;
            } else {
                datos[nombreCuenta].saldo -= monto;
            }

            datos[nombreCuenta].historial.push({ tipo, monto, concepto });

            actualizarUI();
        }

        function eliminarCuenta(nombre) {
            if (confirm(`¿Eliminar la cuenta "${nombre}"?`)) {
                delete datos[nombre];
                actualizarUI();
            }
        }

        actualizarUI();
    </script>
</body>
</html>
