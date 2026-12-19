# SoloLoot

Addon para World of Warcraft 3.3.5a que lootea automáticamente solo lo que elijas. Útil para farmear cosas específicas rápidamente sin llenar las bolsas. 

## Instalación

Descargar el ZIP de SoloLoot desde [Releases](https://github.com/Tostti/SoloLoot/releases/latest), extraerlo en `Interface/AddOns/` y reiniciar el juego. La carpeta tiene que llamarse exactamente `SoloLoot`.

## Uso

Abrir la configuración con `/sololoot`. Se puede:

- Agregar items escribiendo el nombre, arrastrándolos a la ventana o con Shift+clic teniendo el cursor en el cuadro de texto.
- Incluir todos los items cuyo nombre contenga un texto.
- Lootear todo a partir de una calidad mínima.
- Elegir si se lootea el dinero y si la ventana de botín se cierra al terminar.

Hasta agregar items o elegir una calidad mínima, solo lootea el dinero: el resto queda en el cadáver.

### Omitir el addon con Shift

Para lootear un cadáver sin el filtro, mantener **Shift** mientras se hace clic derecho sobre él, hasta que se abra el botín. El addon no interviene y el juego actúa como siempre:

- Con la configuración por defecto del juego, Shift es la tecla de despojo automático, así que se lootea **todo**.
- Si en las opciones de interfaz se asigna otra tecla al despojo automático (o ninguna), Shift abre la ventana normal para elegir a mano.

El despojo automático del juego tiene que estar desactivado (viene así por defecto). Si está activado, el juego lootea todo por su cuenta, sin pasar por el filtro.

La ventana está en español, pero el addon funciona en cualquier idioma: los nombres se agregan como aparecen en el cliente.

> [!WARNING]  
> El addon funciona comparando texto. Si bien no distingue entre mayúsculas y minúsculas, si necesita tener correctamente los acentos (Por ejemplo "Paño rúnico").

# Screenshots

<img width="431" height="605" alt="image" src="https://github.com/user-attachments/assets/8feba1d4-37a0-4387-994e-8f1b5bea4649" />
<img width="431" height="605" alt="image" src="https://github.com/user-attachments/assets/03c879a5-df09-4710-b564-6c87d32ff05c" />

# Licencia

[MIT](LICENSE)
