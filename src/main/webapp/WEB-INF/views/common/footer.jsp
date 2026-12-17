<%@ page pageEncoding="UTF-8" %>
<%-- ===== Pie de página institucional UEP (compartido en todas las pantallas) ===== --%>
<style>
  .pie{background:#0b1f3a;color:#A3A5C4;padding:30px 0 0;font-size:.9rem;position:relative;overflow:hidden;text-align:left;}
  .pie .contenedor{width:100%;max-width:100%;margin-inline:auto;padding-inline:48px;position:relative;z-index:1;}
  .pie-rejilla{display:flex;align-items:center;flex-wrap:wrap;justify-content:space-between;gap:20px;padding-bottom:18px;}
  .pie-dato{display:flex;align-items:center;gap:10px;}
  .pie-dato svg{width:18px;height:18px;color:#f7941e;flex-shrink:0;}
  .pie-dato strong{color:#d3d7ec;font-weight:600;}
  .pie-lema,.pie-dato,.pie-redes{border-left:1px solid rgba(255,255,255,.13);padding-left:22px;}
  .pie-marca{display:flex;align-items:center;gap:14px;}
  .pie-marca .logo-pie{height:68px;width:auto;filter:brightness(0) invert(1);}
  .pie-lema{font-family:'Courier New',monospace;letter-spacing:.12em;font-size:.72rem;color:#8f93b8;margin:0;line-height:1.6;position:relative;padding-bottom:14px;}
  .pie-lema::after{content:"";position:absolute;left:22px;bottom:0;width:36px;height:2px;background:#f7941e;}
  .pie-redes{display:flex;gap:10px;}
  .pie-redes a{width:38px;height:38px;border-radius:50%;background:#f7941e;display:flex;align-items:center;justify-content:center;color:#fff;transition:background .2s,transform .2s;}
  .pie-redes a:hover{background:#d97c0a;transform:translateY(-2px);}
  .pie-redes svg{width:18px;height:18px;}
  .pie-bajo{border-top:1px solid rgba(255,255,255,.12);padding:13px 48px;font-size:.79rem;display:flex;justify-content:space-between;gap:16px;flex-wrap:wrap;}
  .pie-bajo span:last-child{font-weight:700;color:#e8ecf6;}
  @media (max-width:760px){
    .pie .contenedor{padding-inline:20px;}
    .pie-rejilla{flex-direction:column;align-items:center;text-align:center;gap:12px;}
    .pie-marca{flex-direction:column;}
    .pie-marca .logo-pie{height:62px;}
    .pie-lema{text-align:center;}
    .pie-lema::after{left:50%;transform:translateX(-50%);}
    .pie-dato,.pie-redes{border-left:none;padding-left:0;}
    .pie-dato{width:100%;background:rgba(255,255,255,.05);border:1px solid rgba(255,255,255,.10);border-radius:16px;padding:12px 16px;gap:14px;text-align:left;justify-content:flex-start;}
    .pie-dato svg{width:40px;height:40px;padding:10px;box-sizing:border-box;background:#f7941e;color:#fff;border-radius:50%;}
    .pie-redes{justify-content:center;gap:14px;margin-top:4px;}
    .pie-bajo{flex-direction:column;align-items:center;text-align:center;gap:6px;padding-inline:20px;}
  }
</style>
<footer class="pie">
  <div class="contenedor">
    <div class="pie-rejilla">
      <div class="pie-marca">
        <img class="logo-pie" src="${pageContext.request.contextPath}/img/logo-transparente.png" alt="Universidad Evang&eacute;lica del Paraguay">
      </div>
      <div class="pie-dato">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path stroke-linecap="round" stroke-linejoin="round" d="M15 10.5a3 3 0 1 1-6 0 3 3 0 0 1 6 0Z"/><path stroke-linecap="round" stroke-linejoin="round" d="M19.5 10.5c0 7.142-7.5 11.25-7.5 11.25S4.5 17.642 4.5 10.5a7.5 7.5 0 1 1 15 0Z"/></svg>
        <span><strong>Filial Limpio</strong><br>Avda. Costa Azul 150 c/ Ruta 3</span>
      </div>
      <div class="pie-dato">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path stroke-linecap="round" stroke-linejoin="round" d="M2.25 6.75c0 8.284 6.716 15 15 15h2.25a2.25 2.25 0 0 0 2.25-2.25v-1.372c0-.516-.351-.966-.852-1.091l-4.423-1.106c-.44-.11-.902.055-1.173.417l-.97 1.293c-.282.376-.769.542-1.21.38a12.035 12.035 0 0 1-7.143-7.143c-.162-.441.004-.928.38-1.21l1.293-.97c.363-.271.527-.734.417-1.173L6.963 3.102a1.125 1.125 0 0 0-1.091-.852H4.5A2.25 2.25 0 0 0 2.25 4.5v2.25Z"/></svg>
        <span>(0971) 771 000</span>
      </div>
      <div class="pie-dato">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path stroke-linecap="round" stroke-linejoin="round" d="M21.75 6.75v10.5a2.25 2.25 0 0 1-2.25 2.25h-15a2.25 2.25 0 0 1-2.25-2.25V6.75m19.5 0A2.25 2.25 0 0 0 19.5 4.5h-15a2.25 2.25 0 0 0-2.25 2.25m19.5 0v.243a2.25 2.25 0 0 1-1.07 1.916l-7.5 4.615a2.25 2.25 0 0 1-2.36 0L3.32 8.91a2.25 2.25 0 0 1-1.07-1.916V6.75"/></svg>
        <span>info@oped.uep.edu.py</span>
      </div>
      <div class="pie-redes">
        <a href="https://www.facebook.com/uepcampusoped" target="_blank" rel="noopener" aria-label="Facebook"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M13.5 21v-7.5h2.5l.4-2.9h-2.9V8.7c0-.85.28-1.43 1.5-1.43h1.5V4.68c-.26-.03-1.15-.11-2.19-.11-2.17 0-3.66 1.32-3.66 3.76v2.07H8.1v2.9h2.55V21h2.85Z"/></svg></a>
        <a href="https://www.instagram.com/uepcampusoped" target="_blank" rel="noopener" aria-label="Instagram"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="1" fill="currentColor" stroke="none"/></svg></a>
        <a href="https://www.youtube.com/@UEPCampusOPED" target="_blank" rel="noopener" aria-label="YouTube"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M23 7.5s-.2-1.6-.9-2.3c-.8-.9-1.8-.9-2.2-1C16.8 4 12 4 12 4s-4.8 0-7.9.2c-.4.1-1.4.1-2.2 1C1.2 5.9 1 7.5 1 7.5S.8 9.4.8 11.3v1.4c0 1.9.2 3.8.2 3.8s.2 1.6.9 2.3c.8.9 1.9.8 2.4.9 1.7.2 7.7.2 7.7.2s4.8 0 7.9-.2c.4-.1 1.4-.1 2.2-1 .7-.7.9-2.3.9-2.3s.2-1.9.2-3.8v-1.4c0-1.9-.2-3.8-.2-3.8ZM9.7 15.1V8.9l5.1 3.1-5.1 3.1Z"/></svg></a>
      </div>
    </div>
    <div class="pie-bajo">
      <span>&copy; 2026 Universidad Evang&eacute;lica del Paraguay &mdash; Creada por Ley N.&ordm; 404/1994.</span>
    </div>
  </div>
</footer>
