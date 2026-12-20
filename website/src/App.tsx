import { useEffect, useMemo, useState, type ComponentType } from "react";
import { AnimatePresence, MotionConfig, motion } from "motion/react";
import MotionDirector from "./components/motion/MotionDirector";
import HeroObject from "./components/hero/HeroObject";
import LiquidMetalButton from "./components/hero/LiquidMetalButton";

import { ArrowDownRight, ArrowLeft, ArrowRight, ArrowUpRight, Bell, CalendarDays, Check, ChevronDown, Clock3, Compass, CreditCard, Filter, LayoutDashboard, LogOut, MapPin, Menu, MoreHorizontal, Plus, Search, Scissors, Settings, ShieldCheck, Sparkles, Star, Users, Wallet, X } from "lucide-react";
import { Button } from "./components/ui/button";
import { Input } from "./components/ui/input";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "./components/ui/card";
import { Dialog, DialogContent, DialogDescription, DialogHeader, DialogTitle, DialogTrigger } from "./components/ui/dialog";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "./components/ui/table";
import { BentoCard, BentoGrid } from "./components/ui/bento-grid";
import { Marquee } from "./components/ui/marquee";


function supportsPaperWebGL() {
  try {
    const canvas = document.createElement("canvas");
    return Boolean(canvas.getContext("webgl2") || canvas.getContext("webgl"));
  } catch {
    return false;
  }
}

function HeroPaperGradient() {
  const [Shader, setShader] = useState<ComponentType<any> | null>(null);

  useEffect(() => {
    let active = true;
    let request = 0;
    const motionPreference = window.matchMedia("(prefers-reduced-motion: reduce)");

    const loadShader = () => {
      const currentRequest = ++request;
      if (motionPreference.matches || !supportsPaperWebGL()) {
        setShader(null);
        return;
      }

      void import("@paper-design/shaders-react")
        .then(({ MeshGradient }) => {
          if (active && currentRequest === request) setShader(() => MeshGradient);
        })
        .catch(() => {
          if (active && currentRequest === request) setShader(null);
        });
    };

    loadShader();
    motionPreference.addEventListener("change", loadShader);
    return () => {
      active = false;
      motionPreference.removeEventListener("change", loadShader);
    };
  }, []);

  return (
    <div className="landing-paper-gradient" aria-hidden="true">
      {Shader ? (
        <Shader
          colors={["#17130e", "#725735", "#c7a36a", "#30251a"]}
          speed={0.16}
          distortion={0.48}
          swirl={0.34}
          grainMixer={0.08}
          grainOverlay={0.12}
          style={{ position: "absolute", inset: 0, width: "100%", height: "100%" }}
        />
      ) : (
        <div className="landing-paper-gradient-fallback" />
      )}
    </div>
  );
}

type Mode = "client" | "pro";
const shops = [
  { name: "The Golden Chair", area: "Las Mercedes, Caracas", rating: "4.9", reviews: 128, price: "$18", tag: "Selección Stylo", image: "photo-1621605815971-fbc98d665033", services: ["Corte clásico", "Fade premium", "Barba"] },
  { name: "Distrito Barber", area: "Chacao, Caracas", rating: "4.8", reviews: 96, price: "$15", tag: "Muy solicitado", image: "photo-1503951914875-452162b0f3f1", services: ["Corte + barba", "Fade", "Perfilado"] },
  { name: "Casa de Barbería", area: "Altamira, Caracas", rating: "4.9", reviews: 74, price: "$20", tag: "Experiencia premium", image: "photo-1599351431202-1e0f0137899a", services: ["Corte ejecutivo", "Afeitado", "Tratamiento"] }
];
const appointments = [
  { person: "Andrés Mendoza", service: "Corte + barba", date: "Hoy · 10:30 AM", status: "Confirmada", amount: "$22" },
  { person: "Gabriel Rojas", service: "Fade premium", date: "Hoy · 12:00 PM", status: "Pendiente", amount: "$16" },
  { person: "Mateo Silva", service: "Corte clásico", date: "Hoy · 2:30 PM", status: "Confirmada", amount: "$18" },
  { person: "Diego Pérez", service: "Perfilado de barba", date: "Mañana · 9:00 AM", status: "Pendiente", amount: "$10" }
];
function Brand() { return <div className="flex items-center gap-3"><div className="brand-mark">S<span>.</span></div><div><div className="font-display text-[15px] font-extrabold tracking-[.22em]">STYLO</div><div className="text-[8px] tracking-[.22em] text-[#9d8c70]">TU ESTILO. TU TIEMPO.</div></div></div>; }
function ModeGate({ onChoose }: { onChoose: (mode: Mode) => void }) {
  const goToModes = () => document.getElementById("stylo-modes")?.scrollIntoView({ behavior: window.matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth", block: "start" });
  return <main className="stylo-landing">
    <header className="landing-nav">
      <Brand />
      <nav aria-label="Navegación principal">
        <a href="#stylo-experience">La experiencia</a>
        <a href="#stylo-clients">Para clientes</a>
        <a href="#stylo-pros">Para profesionales</a>
      </nav>
      <button className="landing-nav-cta" onClick={goToModes}>Elegir acceso <ArrowDownRight size={15}/></button>
    </header>

    <section className="landing-hero">
      <HeroPaperGradient />
      
      <div className="landing-hero-copy">
        <div className="eyebrow"><span/> UNA NUEVA CULTURA DEL CUIDADO PERSONAL</div>
        <h1 className="landing-title" aria-label="Tu estilo merece su propio lugar."><span className="landing-title-line">Tu estilo merece</span><span className="landing-title-line landing-title-line-accent">su propio lugar.</span></h1>
        <p className="landing-lead">Descubre barberías con identidad, conecta con profesionales y organiza tu próxima visita desde un solo espacio.</p>
        <div className="landing-actions">
          <LiquidMetalButton onClick={()=>onChoose("client")}>Descubrir barberías <ArrowUpRight size={16}/></LiquidMetalButton>
          <button className="landing-secondary" onClick={()=>onChoose("pro")}>Soy profesional <ArrowUpRight size={16}/></button>
        </div>
        <div className="landing-proof"><span className="proof-dot"/> Una experiencia para clientes y profesionales</div>
      </div>
      <div className="landing-hero-visual" role="img" aria-label="Interior de una barbería contemporánea"><HeroObject/>
        <div className="hero-visual-label"><span>STYLO / 001</span><span>ESTILO ENCUENTRA EXPERIENCIA</span></div>
        <div className="hero-visual-caption"><span>El cuidado personal,</span><strong>conectado.</strong></div>
      </div>
      <div className="landing-vertical-note">TU ESTILO. TU TIEMPO. — 2026</div>
    </section>

    <motion.section className="landing-intro" id="stylo-experience" initial={{ opacity: 0, y: 20 }} whileInView={{ opacity: 1, y: 0 }} viewport={{ once: true, amount: 0.18 }} transition={{ type: "spring", stiffness: 300, damping: 24, mass: 0.82, bounce: 0.12 }}>
      <div className="eyebrow"><span/> MÁS QUE UNA RESERVA</div>
      <div className="landing-intro-grid">
        <h2>Un buen corte<br/>empieza <em>conectando.</em></h2>
        <p>Stylo reúne en un mismo lugar el descubrimiento de barberías, la elección de servicios y la gestión de citas. Menos vueltas para encontrar tu espacio. Más claridad para llevar tu negocio.</p>
      </div>
    </motion.section>

    <motion.section className="landing-split" id="stylo-clients" initial={{ opacity: 0, x: -22 }} whileInView={{ opacity: 1, x: 0 }} viewport={{ once: true, amount: 0.18 }} transition={{ type: "spring", stiffness: 280, damping: 25, mass: 0.85, bounce: 0.1 }}>
      <div className="landing-split-image client-image" role="img" aria-label="Experiencia de corte en una barbería"/>
      <div className="landing-split-copy">
        <div className="eyebrow"><span/> PARA QUIENES BUSCAN SU ESTILO</div>
        <h2>Encuentra el lugar.<br/><em>Disfruta el momento.</em></h2>
        <p>Explora espacios, conoce sus servicios y solicita una cita con el profesional que entiende lo que buscas.</p>
        <ul><li><Compass size={17}/> Descubre barberías y sus propuestas</li><li><Scissors size={17}/> Compara servicios antes de elegir</li><li><CalendarDays size={17}/> Organiza tus próximas reservas</li></ul>
        <button className="landing-text-link" onClick={()=>onChoose("client")}>Entrar como cliente <ArrowUpRight size={16}/></button>
      </div>
    </motion.section>

    <motion.section className="landing-editorial" aria-label="Selección de barberías de ejemplo" initial={{ opacity: 0, y: 16, scale: 0.99 }} whileInView={{ opacity: 1, y: 0, scale: 1 }} viewport={{ once: true, amount: 0.18 }} transition={{ type: "spring", stiffness: 320, damping: 26, mass: 0.8, bounce: 0.1 }}>
      <div className="eyebrow"><span/> ESPACIOS CON PERSONALIDAD</div>
      <div className="landing-editorial-head"><h2>La próxima parada<br/><em>de tu estilo.</em></h2><p>Una muestra de los espacios que puedes descubrir en Stylo.</p></div>
      <div className="landing-place-list">
        <div><span>01</span><strong>The Golden Chair</strong><small>Las Mercedes · Caracas</small><b>04.9</b></div>
        <div><span>02</span><strong>Distrito Barber</strong><small>Chacao · Caracas</small><b>04.8</b></div>
        <div><span>03</span><strong>Casa de Barbería</strong><small>Altamira · Caracas</small><b>04.9</b></div>
      </div>
      <p className="landing-demo-note">Nombres, ubicaciones y valoraciones ilustrativas de la demostración.</p>
    </motion.section>

    <motion.section className="landing-split pro-section" id="stylo-pros" initial={{ opacity: 0, x: 22 }} whileInView={{ opacity: 1, x: 0 }} viewport={{ once: true, amount: 0.18 }} transition={{ type: "spring", stiffness: 280, damping: 25, mass: 0.85, bounce: 0.1 }}>
      <div className="landing-split-copy">
        <div className="eyebrow"><span/> PARA QUIENES HACEN DEL ESTILO SU OFICIO</div>
        <h2>Tu talento al frente.<br/><em>Tu negocio en orden.</em></h2>
        <p>Una vista clara para administrar el día a día de tu barbería y dedicar más atención a cada cliente.</p>
        <ul><li><CalendarDays size={17}/> Consulta y organiza tu agenda</li><li><Users size={17}/> Mantén tu directorio de clientes</li><li><Scissors size={17}/> Presenta tus servicios con claridad</li></ul>
        <button className="landing-text-link" onClick={()=>onChoose("pro")}>Entrar como profesional <ArrowUpRight size={16}/></button>
      </div>
      <div className="landing-split-image pro-image" role="img" aria-label="Estación de trabajo de un barbero profesional"/>
    </motion.section>

    <motion.section className="landing-steps" initial={{ opacity: 0, y: 16 }} whileInView={{ opacity: 1, y: 0 }} viewport={{ once: true, amount: 0.18 }} transition={{ type: "spring", stiffness: 300, damping: 24, mass: 0.82, bounce: 0.12 }}>
      <div className="eyebrow"><span/> SENCILLO DESDE EL PRIMER PASO</div>
      <h2>Conecta. Elige.<br/><em>Haz que suceda.</em></h2>
      <div className="landing-step-grid">
        <article><span>01</span><h3>Descubre</h3><p>Encuentra espacios y conoce lo que ofrece cada barbería.</p></article>
        <article><span>02</span><h3>Elige</h3><p>Revisa los servicios y selecciona el que mejor encaja contigo.</p></article>
        <article><span>03</span><h3>Solicita</h3><p>Propón una fecha y hora para que el negocio confirme disponibilidad.</p></article>
      </div>
      <p className="landing-demo-note">Las solicitudes de esta versión son demostrativas; la disponibilidad real requiere conexión con el negocio.</p>
    </motion.section>

    <motion.section className="landing-quote" initial={{ opacity: 0, y: 12 }} whileInView={{ opacity: 1, y: 0 }} viewport={{ once: true, amount: 0.18 }} transition={{ type: "spring", stiffness: 340, damping: 28, mass: 0.8, bounce: 0.08 }}>
      <div className="eyebrow"><span/> STYLO / FILOSOFÍA</div>
      <p>El estilo no es solo cómo te ves.<br/><em>También es cómo eliges vivirlo.</em></p>
      <span>STYLO — TU ESTILO. TU TIEMPO.</span>
    </motion.section>

    <motion.section className="landing-entry" id="stylo-modes" initial={{ opacity: 0, y: 24, scale: 0.985 }} whileInView={{ opacity: 1, y: 0, scale: 1 }} viewport={{ once: true, amount: 0.18 }} transition={{ type: "spring", stiffness: 300, damping: 23, mass: 0.82, bounce: 0.14 }}>
      <div className="landing-entry-heading">
        <div>
          <div className="eyebrow"><span/> COMIENZA POR TU ESPACIO</div>
          <h2>¿Cómo quieres vivir <em>Stylo?</em></h2>
          <p>Dos espacios. Una misma experiencia.</p>
        </div>
        <span className="landing-entry-index">ELIGE TU ACCESO <ArrowDownRight size={15}/></span>
      </div>
      <div className="landing-mode-grid">
        <motion.button className="landing-mode-card mode-card-client" aria-label="Entrar a Stylo como cliente" onClick={()=>onChoose("client")} whileHover={{ y: -6, scale: 1.012 }} whileTap={{ scale: 0.99 }} transition={{ type: "spring", stiffness: 340, damping: 23, bounce: 0.14 }}>
          <span className="mode-card-kicker">01 <i/> EXPERIENCIA PERSONAL</span>
          <strong>Soy cliente<span>.</span></strong>
          <small>Descubre barberías, compara servicios y organiza tus reservas.</small>
          <b>ENTRAR COMO CLIENTE <ArrowUpRight size={16}/></b>
          <span className="mode-card-watermark">S</span>
        </motion.button>
        <motion.button className="landing-mode-card mode-card-pro" aria-label="Entrar a Stylo como profesional" onClick={()=>onChoose("pro")} whileHover={{ y: -6, scale: 1.012 }} whileTap={{ scale: 0.99 }} transition={{ type: "spring", stiffness: 340, damping: 23, bounce: 0.14 }}>
          <span className="mode-card-kicker">02 <i/> ESPACIO DE NEGOCIO</span>
          <strong>Soy profesional<span>.</span></strong>
          <small>Gestiona tu agenda, clientes y servicios desde un solo lugar.</small>
          <b>ENTRAR AL PANEL <ArrowUpRight size={16}/></b>
          <span className="mode-card-watermark">S</span>
        </motion.button>
      </div>
    </motion.section>

    <footer className="landing-footer"><Brand/><span>© 2026 STYLO</span><span>HECHO CON VISIÓN EN VENEZUELA</span></footer>
  </main>;
}
function Sidebar({ mode, page, setPage, onLogout }: { mode: Mode; page: string; setPage: (v:string)=>void; onLogout:()=>void }) {
  const [settingsOpen, setSettingsOpen] = useState(false);
  const links = mode === "client"
    ? [{id:"discover",label:"Descubrir",icon:Compass},{id:"appointments",label:"Mis reservas",icon:CalendarDays},{id:"favorites",label:"Favoritos",icon:Star}]
    : [{id:"overview",label:"Resumen",icon:LayoutDashboard},{id:"agenda",label:"Agenda",icon:CalendarDays},{id:"customers",label:"Clientes",icon:Users},{id:"services",label:"Servicios",icon:Scissors}];

  return (
    <aside className="sidebar">
      <div className="px-7 pb-9 pt-8"><Brand/></div>
      <div className="px-4">
        <div className="mb-3 px-3 text-[9px] font-bold tracking-[.2em] text-[#766d5e]">{mode === "client" ? "TU EXPERIENCIA" : "GESTIÓN DEL NEGOCIO"}</div>
        {links.map(({id,label,icon:Icon}) => (
          <button key={id} onClick={() => setPage(id)} className={`side-link ${page === id ? "active" : ""}`}>
            <Icon size={17}/>{label}{id === "appointments" && <span className="ml-auto rounded-full bg-white/10 px-2 py-0.5 text-[10px]">2</span>}
          </button>
        ))}
      </div>
      <div className="mt-auto px-4 pb-6">
        <div className="mb-3 px-3 text-[9px] font-bold tracking-[.2em] text-[#766d5e]">CUENTA</div>
        <button className="side-link" onClick={() => setSettingsOpen(true)}><Settings size={17}/>Configuración</button>
        <button className="side-link" onClick={onLogout}><LogOut size={17}/>Cerrar sesión</button>
        <div className="mt-6 flex items-center gap-3 rounded-xl border border-white/10 bg-white/[.025] p-3">
          <div className="avatar">{mode === "client" ? "MC" : "GC"}</div>
          <div className="min-w-0">
            <div className="truncate text-xs font-semibold">{mode === "client" ? "Mauricio Carrero" : "The Golden Chair"}</div>
            <div className="mt-1 text-[10px] text-muted-foreground">{mode === "client" ? "Cuenta cliente" : "Cuenta profesional"}</div>
          </div>
          <MoreHorizontal className="ml-auto text-muted-foreground" size={16}/>
        </div>
      </div>
      <Dialog open={settingsOpen} onOpenChange={setSettingsOpen}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Configuración de Stylo</DialogTitle>
            <DialogDescription>Preferencias de tu espacio actual.</DialogDescription>
          </DialogHeader>
          <div className="space-y-4">
            <div className="rounded-xl border border-border bg-background/60 p-4">
              <div className="text-[9px] font-bold tracking-[.16em] text-[#b99a68]">MODO ACTIVO</div>
              <div className="mt-2 font-display text-base font-semibold">{mode === "client" ? "Experiencia cliente" : "Espacio profesional"}</div>
              <p className="mt-1 text-xs leading-5 text-muted-foreground">Para cambiar de modo, cierra la sesión y elige el otro acceso desde el inicio.</p>
            </div>
            <div className="rounded-xl border border-border bg-background/60 p-4">
              <div className="text-[9px] font-bold tracking-[.16em] text-[#b99a68]">IDENTIDAD VISUAL</div>
              <div className="mt-2 text-sm font-semibold">Carbón y champagne</div>
              <p className="mt-1 text-xs text-muted-foreground">Manrope para interfaz · Playfair Display para acentos editoriales.</p>
            </div>
            <p className="text-xs leading-5 text-muted-foreground">Las preferencias de movimiento siguen la configuración de accesibilidad de tu dispositivo.</p>
          </div>
          <Button className="mt-5 w-full" onClick={() => setSettingsOpen(false)}>Listo</Button>
        </DialogContent>
      </Dialog>
    </aside>
  );
}
function Topbar({ mode, title, subtitle, query, setQuery }: {mode:Mode;title:string;subtitle:string;query?:string;setQuery?:(v:string)=>void}) {
 return <header className="topbar"><div className="min-w-0"><div className="text-[9px] font-semibold tracking-[.2em] text-[#a98b5e]">{mode==="client"?"ESPACIO CLIENTE":"STYLO BUSINESS"}</div><h1 className="mt-1 truncate font-display text-xl font-bold">{title}</h1><p className="mt-1 hidden text-xs text-muted-foreground sm:block">{subtitle}</p></div><div className="flex items-center gap-3">{setQuery&&<div className="relative hidden w-64 md:block"><Search className="absolute left-3 top-3 text-muted-foreground" size={16}/><Input value={query} onChange={e=>setQuery(e.target.value)} placeholder="Buscar barberías..." className="h-10 pl-9"/></div>}<button className="icon-button relative"><Bell size={17}/><i/></button><div className="avatar hidden sm:grid">{mode==="client"?"MC":"GC"}</div></div></header>;
}
function Status({value}:{value:string}) { return <span className={`status ${value==="Confirmada"?"good":"waiting"}`}><i/>{value}</span>; }
function ClientView({page,onNavigate}:{page:string;onNavigate:(v:string)=>void}) {
 const [query,setQuery]=useState(""); const [filter,setFilter]=useState("Todas"); const [book,setBook]=useState<typeof shops[number]|null>(null); const [confirmed,setConfirmed]=useState(false);
 const filtered=useMemo(()=>shops.filter(s=>(s.name+s.area).toLowerCase().includes(query.toLowerCase())&&(filter==="Todas"||s.tag===filter)),[query,filter]);
 if(page==="appointments") return <><Topbar mode="client" title="Mis reservas" subtitle="Organiza tus próximas visitas y consulta tu historial."/><div className="page-content"><div className="mb-7 flex flex-wrap items-end justify-between gap-4"><div><div className="eyebrow"><span/> TU AGENDA PERSONAL</div><h2 className="section-title mt-3">Tus próximos momentos.</h2></div><Button onClick={()=>onNavigate("discover")} variant="outline">Explorar barberías <ArrowUpRight size={15}/></Button></div><Card><Table><TableHeader><TableRow><TableHead>Barbería / Servicio</TableHead><TableHead>Fecha</TableHead><TableHead>Estado</TableHead><TableHead>Total</TableHead></TableRow></TableHeader><TableBody>{appointments.slice(0,3).map((a,i)=><TableRow key={a.person}><TableCell><div className="font-semibold">{shops[i].name}</div><div className="mt-1 text-xs text-muted-foreground">{a.service}</div></TableCell><TableCell>{a.date}</TableCell><TableCell><Status value={a.status}/></TableCell><TableCell className="font-semibold">{a.amount}</TableCell></TableRow>)}</TableBody></Table></Card></div></>;
 if(page==="favorites") return <><Topbar mode="client" title="Tus favoritos" subtitle="Los espacios que guardaste para volver."/><div className="page-content"><h2 className="section-title mb-6">Lugares que te inspiran.</h2><ShopGrid list={shops.slice(0,2)} onBook={setBook}/></div><BookingDialog shop={book} onClose={()=>setBook(null)} confirmed={confirmed} onConfirm={()=>setConfirmed(true)}/></>;
 return <><Topbar mode="client" title="Descubre tu próximo estilo" subtitle="Encuentra espacios extraordinarios cerca de ti." query={query} setQuery={setQuery}/><div className="page-content"><section className="welcome-banner"><div className="relative z-10 max-w-lg"><div className="eyebrow"><span/> TU PRÓXIMA EXPERIENCIA COMIENZA AQUÍ</div><h2 className="mt-5 font-editorial text-4xl leading-tight sm:text-5xl">El lugar correcto.<br/><em>El estilo que buscas.</em></h2><p className="mt-4 max-w-sm text-sm leading-7 text-[#c4b9a7]">Descubre barberías con personalidad y encuentra a ese profesional que entiende lo que buscas.</p><Button className="mt-6" onClick={()=>document.getElementById("shops")?.scrollIntoView({behavior:"smooth"})}>Explorar barberías <ArrowDownRight size={16}/></Button></div></section><div className="mt-10 flex flex-wrap items-end justify-between gap-4" id="shops"><div><div className="eyebrow"><span/> SELECCIÓN STYLO</div><h2 className="section-title mt-3">Espacios para descubrir.</h2></div><div className="flex flex-wrap gap-2">{["Todas","Selección Stylo","Muy solicitado","Experiencia premium"].map(f=><button key={f} onClick={()=>setFilter(f)} className={`filter-chip ${filter===f?"selected":""}`}>{f}</button>)}</div></div><div className="mt-6"><ShopGrid list={filtered} onBook={setBook}/>{filtered.length===0&&<p className="py-14 text-center text-sm text-muted-foreground">No encontramos espacios con esa búsqueda.</p>}</div><section className="mt-16 overflow-hidden border-t border-white/[.08] pt-9"><div className="mb-6 flex flex-wrap items-end justify-between gap-3"><div><div className="eyebrow"><span/> COMUNIDAD STYLO</div><h3 className="mt-3 font-editorial text-2xl">Barberías con identidad.</h3></div><span className="text-[9px] tracking-[.14em] text-[#817866]">MARCAS DE EJEMPLO · CATÁLOGO DEMO</span></div><Marquee pauseOnHover repeat={2} className="[--marquee-duration:42s]"><div className="flex h-20 min-w-[210px] items-center justify-center gap-3 rounded-xl border border-white/[.07] bg-white/[.025] px-7"><span className="font-editorial text-2xl tracking-wide text-[#d8c8a9]">THE GOLDEN CHAIR</span><Sparkles size={14} className="text-[#b99a68]"/></div><div className="flex h-20 min-w-[210px] items-center justify-center rounded-xl border border-white/[.07] bg-white/[.025] px-7 font-display text-lg font-extrabold tracking-[.18em] text-[#c7a36a]">DISTRITO<br/>BARBER</div><div className="flex h-20 min-w-[210px] items-center justify-center rounded-xl border border-white/[.07] bg-white/[.025] px-7 font-editorial text-2xl italic text-[#d8c8a9]">Casa de Barbería</div></Marquee></section></div><BookingDialog shop={book} onClose={()=>setBook(null)} confirmed={confirmed} onConfirm={()=>setConfirmed(true)}/></>;
}
function ShopGrid({list,onBook}:{list:typeof shops;onBook:(s:typeof shops[number])=>void}) { return <motion.div className="grid gap-5 md:grid-cols-2 xl:grid-cols-3" initial="hidden" whileInView="visible" viewport={{ once: true, amount: 0.18 }} variants={{ hidden: {}, visible: { transition: { staggerChildren: 0.09 } } }}>{list.map(s=><motion.div key={s.name} variants={{ hidden: { opacity: 0, y: 18, scale: 0.985 }, visible: { opacity: 1, y: 0, scale: 1 } }} whileHover={{ y: -4, scale: 1.008 }} whileTap={{ scale: 0.99 }} transition={{ type: "spring", stiffness: 320, damping: 24, mass: 0.8, bounce: 0.12 }}><Card className="shop-card overflow-hidden"><div className="shop-image" style={{backgroundImage:`url(https://images.unsplash.com/${s.image}?auto=format&fit=crop&w=900&q=85)`}}><span className="shop-tag">{s.tag}</span><button className="favorite"><Star size={16}/></button></div><CardContent className="p-5"><div className="flex items-start justify-between gap-3"><div><h3 className="font-display text-lg font-bold">{s.name}</h3><div className="mt-2 flex items-center gap-1.5 text-xs text-muted-foreground"><MapPin size={13}/>{s.area}</div></div><div className="flex items-center gap-1 text-xs font-semibold text-[#d9b77e]"><Star size={13} fill="currentColor"/>{s.rating}<span className="font-normal text-muted-foreground">({s.reviews})</span></div></div><div className="mt-5 flex items-center justify-between border-t border-border pt-4"><div><div className="text-[9px] tracking-widest text-muted-foreground">SERVICIOS DESDE</div><div className="mt-1 font-display text-xl font-bold">{s.price}</div></div><Button size="sm" onClick={()=>onBook(s)}>Ver y reservar <ArrowUpRight size={14}/></Button></div></CardContent></Card></motion.div>)}</motion.div>; }
function BookingDialog({shop,onClose,confirmed,onConfirm}:{shop:typeof shops[number]|null;onClose:()=>void;confirmed:boolean;onConfirm:()=>void}) { const [service,setService]=useState("Corte clásico"); const [date,setDate]=useState("2026-12-22"); const [time,setTime]=useState("10:30"); return <Dialog open={!!shop} onOpenChange={v=>!v&&onClose()}><DialogContent><DialogHeader><div className="eyebrow"><span/> RESERVA STYLO</div><DialogTitle>{confirmed?"Solicitud preparada":shop?.name}</DialogTitle><DialogDescription>{confirmed?"Tu solicitud de reserva se ha registrado en esta demostración.":"Elige un servicio y un horario para solicitar tu próxima cita."}</DialogDescription></DialogHeader>{confirmed?<div className="rounded-xl border border-[#c7a36a]/30 bg-[#c7a36a]/10 p-5 text-sm leading-6 text-[#e6d3ae]"><Check className="mb-3 text-gold"/>Solicitud lista. El negocio deberá confirmar la disponibilidad.</div>:<div className="space-y-4"><label className="field-label">SERVICIO<select className="field-select" value={service} onChange={e=>setService(e.target.value)}>{(shop?.services||[]).map(s=><option key={s}>{s}</option>)}</select></label><div className="grid grid-cols-2 gap-3"><label className="field-label">FECHA<input className="field-select" type="date" value={date} onChange={e=>setDate(e.target.value)}/></label><label className="field-label">HORA<select className="field-select" value={time} onChange={e=>setTime(e.target.value)}>{["09:00","10:30","12:00","14:30","16:00"].map(t=><option key={t}>{t}</option>)}</select></label></div><div className="rounded-xl bg-white/[.04] p-3 text-xs leading-5 text-muted-foreground">La disponibilidad mostrada es ilustrativa. La reserva real requiere conectar el backend y validar los horarios del negocio.</div><Button className="w-full" onClick={onConfirm}>Solicitar reserva <ArrowRight size={15}/></Button></div>}{confirmed&&<Button className="w-full" onClick={()=>{onClose();}}>Cerrar</Button>}</DialogContent></Dialog>; }
function ProView({page}:{page:string}) {
 const [rows,setRows]=useState(appointments);
 const [showNew,setShowNew]=useState(false);
 const [newName,setNewName]=useState("");
 const title=page==="agenda"?"Agenda y reservas":page==="customers"?"Directorio de clientes":page==="services"?"Servicios de tu barbería":"Resumen del negocio";
 const subtitle = page === "agenda" ? "Controla tus citas y mantén tu jornada organizada." : page === "customers" ? "Conoce a las personas que vuelven a elegir tu barbería." : page === "services" ? "Define tu oferta, precios y duración de cada servicio." : "Una visión clara de la actividad y el crecimiento de tu barbería.";
 return <><Topbar mode="pro" title={title} subtitle={subtitle}/><div className="page-content">{page==="overview"?<><div className="welcome-pro"><div><div className="eyebrow"><span/> SÁBADO, 19 DE DICIEMBRE</div><h2 className="mt-3 font-editorial text-4xl">Buenos días, <em>equipo.</em></h2><p className="mt-2 text-sm text-[#b5aa98]">Aquí tienes lo que está pasando en tu negocio.</p></div><Button onClick={()=>setShowNew(true)}><CalendarDays size={16}/> Nueva reserva</Button></div><div className="mt-8 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">{[{label:"Reservas hoy",value:"12",delta:"+18% vs. semana pasada",icon:CalendarDays},{label:"Ingresos del mes",value:"$2,840",delta:"+12.5% este mes",icon:Wallet},{label:"Clientes atendidos",value:"86",delta:"+8 nuevos clientes",icon:Users},{label:"Valoración",value:"4.9",delta:"De 128 reseñas",icon:Star}].map(k=><Card key={k.label}><CardContent className="p-5"><div className="flex items-center justify-between text-xs text-muted-foreground">{k.label}<k.icon size={17} className="text-[#c7a36a]"/></div><div className="mt-4 font-display text-3xl font-bold" data-count={k.value}>{k.value}</div><div className="mt-2 text-[10px] text-[#b99a68]">{k.delta}</div></CardContent></Card>)}</div><div className="mt-7 grid gap-5 xl:grid-cols-[1.4fr_.8fr]"><Card><CardHeader className="flex-row items-center justify-between"><div><CardTitle>Próximas reservas</CardTitle><CardDescription>Tu agenda para hoy</CardDescription></div><Button size="sm" variant="ghost" onClick={()=>location.hash="agenda"}>Ver agenda <ArrowUpRight size={14}/></Button></CardHeader><CardContent><AppointmentTable rows={rows.slice(0,3)} onStatus={setRows}/></CardContent></Card><Card><CardHeader><CardTitle>Rendimiento semanal</CardTitle><CardDescription>Reservas completadas · últimos 7 días</CardDescription></CardHeader><CardContent><div className="flex h-44 items-end justify-between gap-3 px-2 pt-5">{[42,65,50,84,62,96,73].map((v,i)=><div key={i} className="flex h-full flex-1 flex-col items-center justify-end gap-2"><div className="w-full rounded-t-md bg-gradient-to-t from-[#8e6d3e] to-[#d7b77e]" style={{height:v+"%"}}/><span className="text-[9px] text-muted-foreground">{["J","V","S","D","L","M","X"][i]}</span></div>)}</div><div className="mt-4 flex items-center gap-2 text-xs text-[#b99a68]"><ArrowUpRight size={14}/> 14.8% <span className="text-muted-foreground">más reservas que la semana anterior</span></div></CardContent></Card></div></>:page==="agenda"?<><div className="mb-6 flex flex-wrap items-center justify-between gap-3"><div><h2 className="section-title">Tu jornada, bajo control.</h2><p className="mt-2 text-xs text-muted-foreground">Gestiona solicitudes y confirma tus próximas citas.</p></div><Button onClick={()=>setShowNew(true)}><CalendarDays size={15}/> Nueva reserva</Button></div><Card><CardContent className="p-2 sm:p-5"><AppointmentTable rows={rows} onStatus={setRows}/></CardContent></Card></>:page==="customers"?<><h2 className="section-title mb-6">Relaciones que hacen crecer tu negocio.</h2><Card><Table><TableHeader><TableRow><TableHead>Cliente</TableHead><TableHead>Última visita</TableHead><TableHead>Visitas</TableHead><TableHead>Preferencia</TableHead></TableRow></TableHeader><TableBody>{["Andrés Mendoza","Gabriel Rojas","Mateo Silva","Diego Pérez","Santiago Flores"].map((n,i)=><TableRow key={n}><TableCell><div className="flex items-center gap-3"><div className="avatar">{n.split(" ").map(x=>x[0]).join("")}</div><span className="font-semibold">{n}</span></div></TableCell><TableCell>{["Hoy","Ayer","12 dic","10 dic","8 dic"][i]}</TableCell><TableCell>{[12,8,5,3,9][i]}</TableCell><TableCell className="text-muted-foreground">{["Fade + barba","Corte clásico","Fade premium","Perfilado","Corte ejecutivo"][i]}</TableCell></TableRow>)}</TableBody></Table></Card></>:<><div className="mb-6 flex items-center justify-between"><div><h2 className="section-title">Tu catálogo de servicios.</h2><p className="mt-2 text-xs text-muted-foreground">Mantén tu oferta clara y actualizada.</p></div><Button onClick={()=>setShowNew(true)}><Plus size={15}/> Añadir servicio</Button></div><BentoGrid className="mt-2 xl:grid-cols-3"><BentoCard className="sm:col-span-2 xl:col-span-2" name="Corte clásico" description="Corte personalizado, acabado limpio y atención al detalle para un estilo que se siente tuyo." Icon={Scissors} price="$18" duration="35 MIN"/><BentoCard name="Fade premium" description="Degradado de precisión con transiciones suaves y acabado definido." Icon={Sparkles} price="$20" duration="45 MIN"/><BentoCard name="Corte + barba" description="Una experiencia completa que combina forma, equilibrio y cuidado." Icon={Star} price="$28" duration="60 MIN"/><BentoCard name="Perfilado de barba" description="Definición y cuidado para mantener cada línea en su lugar." Icon={Clock3} price="$10" duration="20 MIN"/><BentoCard name="Ritual ejecutivo" description="Un momento de cuidado pensado para desconectar y salir renovado." Icon={ShieldCheck} price="$32" duration="70 MIN"/></BentoGrid></>}<Dialog open={showNew} onOpenChange={setShowNew}><DialogContent><DialogHeader><DialogTitle>{page==="services"?"Añadir servicio":"Crear una reserva"}</DialogTitle><DialogDescription>Esta acción es una demostración visual. La conexión al backend se integra en una siguiente etapa.</DialogDescription></DialogHeader><label className="field-label">NOMBRE / CLIENTE<Input value={newName} onChange={e=>setNewName(e.target.value)} placeholder="Escribe un nombre"/></label><Button className="mt-5 w-full" onClick={()=>{if(page==="agenda"||page==="overview")setRows(r=>[{person:newName||"Nuevo cliente",service:"Servicio por definir",date:"Nueva solicitud",status:"Pendiente",amount:"—"},...r]);setNewName("");setShowNew(false);}}>Guardar</Button></DialogContent></Dialog></div></>;
}
function AppointmentTable({rows,onStatus}:{rows:typeof appointments;onStatus:(v:typeof appointments)=>void}) { return <Table><TableHeader><TableRow><TableHead>Cliente</TableHead><TableHead>Servicio / Fecha</TableHead><TableHead>Estado</TableHead><TableHead>Total</TableHead><TableHead/></TableRow></TableHeader><TableBody>{rows.map((a,i)=><TableRow key={a.person}><TableCell><div className="font-semibold">{a.person}</div><div className="mt-1 text-[10px] text-muted-foreground">Cliente Stylo</div></TableCell><TableCell><div>{a.service}</div><div className="mt-1 text-[10px] text-muted-foreground">{a.date}</div></TableCell><TableCell><button onClick={()=>onStatus(rows.map((r,j)=>j===i?{...r,status:r.status==="Confirmada"?"Pendiente":"Confirmada"}:r))}><Status value={a.status}/></button></TableCell><TableCell className="font-semibold">{a.amount}</TableCell><TableCell><button className="text-muted-foreground hover:text-white"><MoreHorizontal size={17}/></button></TableCell></TableRow>)}</TableBody></Table>; }
export default function App() {
  const [mode, setMode] = useState<Mode | null>(null);
  const [page, setPage] = useState("discover");
  const clearHash = () => { if (window.location.hash) window.history.replaceState(null, "", window.location.pathname + window.location.search); };
  const logout = () => { clearHash(); setMode(null); setPage("discover"); };
  const chooseMode = (nextMode: Mode) => {
    clearHash();
    setMode(nextMode);
    setPage(nextMode === "client" ? "discover" : "overview");
  };

  return (
    <MotionConfig reducedMotion="user">
      <MotionDirector key={mode ?? "landing"} />
      <AnimatePresence mode="wait" initial={false}>
        <motion.div
          key={mode ?? "landing"}
          initial={{ opacity: 0, y: 7 }}
          animate={{ opacity: 1, y: 0 }}
          exit={{ opacity: 0, y: -5 }}
          transition={{ duration: 0.24, ease: [0.22, 1, 0.36, 1] }}
        >
          {!mode ? (
            <ModeGate onChoose={chooseMode} />
          ) : (
            <div className="app-shell">
              <Sidebar mode={mode} page={page} setPage={setPage} onLogout={logout} />
              <main className="main-panel">
                <div className="mobile-brand"><Brand/><button onClick={logout} className="text-xs text-muted-foreground">Salir <LogOut size={14}/></button></div>
                <nav className="mobile-nav">
                  {(mode === "client"
                    ? [{ id: "discover", label: "Descubrir", icon: Compass }, { id: "appointments", label: "Reservas", icon: CalendarDays }, { id: "favorites", label: "Favoritos", icon: Star }]
                    : [{ id: "overview", label: "Resumen", icon: LayoutDashboard }, { id: "agenda", label: "Agenda", icon: CalendarDays }, { id: "customers", label: "Clientes", icon: Users }, { id: "services", label: "Servicios", icon: Scissors }]
                  ).map(({ id, label, icon: Icon }) => (
                    <button key={id} onClick={() => setPage(id)} className={page === id ? "selected" : ""}><Icon size={16}/><span>{label}</span></button>
                  ))}
                </nav>
                <AnimatePresence mode="wait" initial={false}>
                  <motion.div
                    key={`${mode}-${page}`}
                    initial={{ opacity: 0, y: 8 }}
                    animate={{ opacity: 1, y: 0 }}
                    exit={{ opacity: 0, y: -5 }}
                    transition={{ duration: 0.2, ease: [0.22, 1, 0.36, 1] }}
                  >
                    {mode === "client" ? <ClientView page={page} onNavigate={setPage}/> : <ProView page={page}/>}
                  </motion.div>
                </AnimatePresence>
                <footer className="app-footer"><span>© 2026 STYLO · TU ESTILO. TU TIEMPO.</span><span>HECHO CON VISIÓN EN VENEZUELA</span></footer>
              </main>
            </div>
          )}
        </motion.div>
      </AnimatePresence>
    </MotionConfig>
  );
}
