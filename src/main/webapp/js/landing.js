// 1. Menú para celulares)
const hamburguesa = document.getElementById('hamburguesa');
const menu = document.getElementById('menu');

hamburguesa.addEventListener('click', function () {
    menu.classList.toggle('abierto');
});

// Al tocar un link del menú en celular, se cierra
document.querySelectorAll('.menu__link, .btn--acceder').forEach(function (link) {
    link.addEventListener('click', function () {
        menu.classList.remove('abierto');
    });
});

// 2. Resaltar en el menú la sección que se está viendo
const secciones = document.querySelectorAll('section[id]');
const links = document.querySelectorAll('.menu__link');

window.addEventListener('scroll', function () {
    let actual = '';
    secciones.forEach(function (seccion) {
        const top = seccion.offsetTop - 120;
        if (window.scrollY >= top) {
            actual = seccion.getAttribute('id');
        }
    });

    links.forEach(function (link) {
        link.classList.remove('menu__link--activo');
        if (link.getAttribute('href') === '#' + actual) {
            link.classList.add('menu__link--activo');
        }
    });
});

// 3. Carrusel del hero 
const slides = document.querySelectorAll('.hero__slide');
if (slides.length > 0) {
    let indice = 0;
    let timer;

    function mostrar(i) {
        slides.forEach(s => s.classList.remove('activa'));
        indice = (i + slides.length) % slides.length;   // vuelve al inicio al pasarse
        slides[indice].classList.add('activa');
    }
    function reiniciarAuto() {
        clearInterval(timer);
        timer = setInterval(() => mostrar(indice + 1), 5000);  // cambia cada 5 seg
    }

    const btnPrev = document.getElementById('heroPrev');
    const btnNext = document.getElementById('heroNext');
    if (btnPrev) btnPrev.addEventListener('click', () => { mostrar(indice - 1); reiniciarAuto(); });
    if (btnNext) btnNext.addEventListener('click', () => { mostrar(indice + 1); reiniciarAuto(); });

    reiniciarAuto();  
}

// 4. Acordeón de "¿Por qué estudiar en la UEP?"
document.querySelectorAll('.item__cab').forEach(function (cabecera) {
    cabecera.addEventListener('click', function () {
        const item = cabecera.parentElement;
        const estabaAbierto = item.classList.contains('abierto');

        // Cerrar todos
        document.querySelectorAll('.acordeon .item').forEach(function (i) {
            i.classList.remove('abierto');
            const signo = i.querySelector('.item__signo');
            if (signo) signo.textContent = '+';
        });

        if (!estabaAbierto) {
            item.classList.add('abierto');
            const signo = item.querySelector('.item__signo');
            if (signo) signo.textContent = '−';
        }
    });
});
