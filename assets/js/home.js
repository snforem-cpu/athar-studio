(() => {
 const items = document.querySelectorAll('.home-service-card,.process-steps>div,.spotlight-art,.spotlight-copy,.manifesto-layout,.home-contact-cta');
 if (!('IntersectionObserver' in window)) { items.forEach(el => el.classList.add('home-visible')); return; }
 const observer = new IntersectionObserver(entries => entries.forEach(entry => {
  if (entry.isIntersecting) { entry.target.classList.add('home-visible'); observer.unobserve(entry.target); }
 }), {threshold:.12});
 items.forEach(el => observer.observe(el));
})();