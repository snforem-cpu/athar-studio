(() => {
 const toggle = document.querySelector('.menu-toggle');
 const nav = document.querySelector('.main-nav');
 if (toggle && nav) {
   toggle.addEventListener('click', () => {
     const open = nav.classList.toggle('is-open');
     toggle.setAttribute('aria-expanded', String(open));
     toggle.textContent = open ? '×' : '☰';
   });
   nav.querySelectorAll('a').forEach(link => link.addEventListener('click', () => {
     nav.classList.remove('is-open');
     toggle.setAttribute('aria-expanded', 'false');
     toggle.textContent = '☰';
   }));
 }
 document.querySelectorAll('[data-year]').forEach(el => el.textContent = new Date().getFullYear());
 const observer = new IntersectionObserver(entries => entries.forEach(entry => {
   if (entry.isIntersecting) { entry.target.classList.add('in-view'); observer.unobserve(entry.target); }
 }), {threshold: .12});
 document.querySelectorAll('.service-card,.story-copy,.story-symbol,.work-details,.contact-card,.closing-cta').forEach(el => observer.observe(el));
})();