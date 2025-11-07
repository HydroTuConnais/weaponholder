// État actuel des valeurs
let currentValues = {
    posX: 0,
    posY: 0,
    posZ: 0,
    rotX: 0,
    rotY: 0,
    rotZ: 0
};

// Références aux éléments
const editor = document.getElementById('editor');
const weaponNameEl = document.getElementById('weaponName');

const posXSlider = document.getElementById('posX');
const posYSlider = document.getElementById('posY');
const posZSlider = document.getElementById('posZ');
const rotXSlider = document.getElementById('rotX');
const rotYSlider = document.getElementById('rotY');
const rotZSlider = document.getElementById('rotZ');

const posXValue = document.getElementById('posXValue');
const posYValue = document.getElementById('posYValue');
const posZValue = document.getElementById('posZValue');
const rotXValue = document.getElementById('rotXValue');
const rotYValue = document.getElementById('rotYValue');
const rotZValue = document.getElementById('rotZValue');

const saveBtn = document.getElementById('saveBtn');
const cancelBtn = document.getElementById('cancelBtn');

// Fonction pour envoyer les données à Lua
function sendToLua(action, data) {
    fetch(`https://${GetParentResourceName()}/${action}`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify(data)
    });
}

// Mise à jour des valeurs affichées
function updateValueDisplay(type, axis, value) {
    const displayValue = type === 'pos' ? (value / 100).toFixed(3) : `${value}°`;

    if (type === 'pos') {
        if (axis === 'X') posXValue.textContent = displayValue;
        if (axis === 'Y') posYValue.textContent = displayValue;
        if (axis === 'Z') posZValue.textContent = displayValue;
    } else {
        if (axis === 'X') rotXValue.textContent = displayValue;
        if (axis === 'Y') rotYValue.textContent = displayValue;
        if (axis === 'Z') rotZValue.textContent = displayValue;
    }
}

// Event listeners pour les sliders de position (EN TEMPS RÉEL)
posXSlider.addEventListener('input', (e) => {
    const value = parseFloat(e.target.value);
    currentValues.posX = value / 100; // Convertir en valeur réelle
    updateValueDisplay('pos', 'X', value);

    // Envoyer la mise à jour EN DIRECT
    sendToLua('updatePosition', {
        axis: 'x',
        value: currentValues.posX
    });
});

posYSlider.addEventListener('input', (e) => {
    const value = parseFloat(e.target.value);
    currentValues.posY = value / 100;
    updateValueDisplay('pos', 'Y', value);

    sendToLua('updatePosition', {
        axis: 'y',
        value: currentValues.posY
    });
});

posZSlider.addEventListener('input', (e) => {
    const value = parseFloat(e.target.value);
    currentValues.posZ = value / 100;
    updateValueDisplay('pos', 'Z', value);

    sendToLua('updatePosition', {
        axis: 'z',
        value: currentValues.posZ
    });
});

// Event listeners pour les sliders de rotation (EN TEMPS RÉEL)
rotXSlider.addEventListener('input', (e) => {
    const value = parseFloat(e.target.value);
    currentValues.rotX = value;
    updateValueDisplay('rot', 'X', value);

    sendToLua('updateRotation', {
        axis: 'x',
        value: value
    });
});

rotYSlider.addEventListener('input', (e) => {
    const value = parseFloat(e.target.value);
    currentValues.rotY = value;
    updateValueDisplay('rot', 'Y', value);

    sendToLua('updateRotation', {
        axis: 'y',
        value: value
    });
});

rotZSlider.addEventListener('input', (e) => {
    const value = parseFloat(e.target.value);
    currentValues.rotZ = value;
    updateValueDisplay('rot', 'Z', value);

    sendToLua('updateRotation', {
        axis: 'z',
        value: value
    });
});

// Boutons
saveBtn.addEventListener('click', () => {
    sendToLua('savePosition', {});
});

cancelBtn.addEventListener('click', () => {
    sendToLua('cancelEdit', {});
});

// Gestion de la touche ESC
document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
        sendToLua('closeEditor', {});
    }
});

// Écoute des messages de Lua
window.addEventListener('message', (event) => {
    const data = event.data;

    switch (data.action) {
        case 'openEditor':
            // Ouvrir l'éditeur avec les valeurs initiales
            editor.style.display = 'block';
            weaponNameEl.textContent = data.weaponName || 'UNKNOWN';

            // Définir les valeurs des sliders
            posXSlider.value = (data.offset.x * 100);
            posYSlider.value = (data.offset.y * 100);
            posZSlider.value = (data.offset.z * 100);
            rotXSlider.value = data.rotation.x;
            rotYSlider.value = data.rotation.y;
            rotZSlider.value = data.rotation.z;

            // Mettre à jour l'affichage
            updateValueDisplay('pos', 'X', data.offset.x * 100);
            updateValueDisplay('pos', 'Y', data.offset.y * 100);
            updateValueDisplay('pos', 'Z', data.offset.z * 100);
            updateValueDisplay('rot', 'X', data.rotation.x);
            updateValueDisplay('rot', 'Y', data.rotation.y);
            updateValueDisplay('rot', 'Z', data.rotation.z);

            // Sauvegarder les valeurs actuelles
            currentValues = {
                posX: data.offset.x,
                posY: data.offset.y,
                posZ: data.offset.z,
                rotX: data.rotation.x,
                rotY: data.rotation.y,
                rotZ: data.rotation.z
            };
            break;

        case 'closeEditor':
            // Fermer l'éditeur
            editor.style.display = 'none';
            break;
    }
});

// Fonction helper pour obtenir le nom de la ressource
function GetParentResourceName() {
    return window.location.hostname === '' ? 'weaponholder' : window.location.hostname;
}
