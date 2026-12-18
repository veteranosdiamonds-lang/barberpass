const progress=document.getElementById("progressBar");
const nav=document.getElementById("nav");
const toggle=document.getElementById("menuToggle");
const year=document.getElementById("year");
const reduced=window.matchMedia("(prefers-reduced-motion: reduce)").matches;
if(year)year.textContent=String(new Date().getFullYear());
if(toggle&&nav){
  toggle.addEventListener("click",()=>{
    const open=nav.classList.toggle("open");
    toggle.setAttribute("aria-expanded",String(open));
    toggle.setAttribute("aria-label",open?"Cerrar menú":"Abrir menú");
  });
  nav.querySelectorAll("a").forEach(a=>a.addEventListener("click",()=>{
    nav.classList.remove("open");
    toggle.setAttribute("aria-expanded","false");
    toggle.setAttribute("aria-label","Abrir menú");
  }));
}
const revealTargets=document.querySelectorAll(".eyebrow,.intro h2,.intro-aside,.wide-image,.manifesto-copy,.experience-head,.step,.duo-copy,.venezuela-copy,.cta-layout>div,.payment-note");
revealTargets.forEach(el=>el.classList.add("reveal-up"));
if(reduced||!("IntersectionObserver"in window)){
  revealTargets.forEach(el=>el.classList.add("is-visible"));
}else{
  const observer=new IntersectionObserver(entries=>{
    entries.forEach(entry=>{
      if(entry.isIntersecting){entry.target.classList.add("is-visible");observer.unobserve(entry.target);}
    });
  },{threshold:.12,rootMargin:"0px 0px -35px 0px"});
  revealTargets.forEach(el=>observer.observe(el));
}
// Scroll-linked 3D: transforms are derived from the current scroll position,
// so objects travel forward and return naturally when the visitor scrolls up.
const objects=[...document.querySelectorAll(".motion-object")];
let ticking=false;
function paintScroll(){
  const max=Math.max(1,document.documentElement.scrollHeight-innerHeight);
  const y=window.scrollY;
  if(progress)progress.style.width=(y/max*100)+"%";
  if(!reduced){
    objects.forEach((obj,index)=>{
      const rect=obj.getBoundingClientRect();
      const center=rect.top+rect.height*.5;
      const normalized=(center-innerHeight*.5)/Math.max(innerHeight,1);
      const depth=Number(obj.dataset.depth||1);
      const travel=Math.max(-1.5,Math.min(1.5,normalized));
      obj.style.setProperty("--scroll-y",(travel*68*depth)+"px");
      obj.style.setProperty("--scroll-rotate",(travel*17*depth+(index%2? -5:5))+"deg");
    });
  }
  ticking=false;
}
function requestPaint(){if(!ticking){ticking=true;requestAnimationFrame(paintScroll);}}
window.addEventListener("scroll",requestPaint,{passive:true});
window.addEventListener("resize",requestPaint,{passive:true});
paintScroll();

/* Absolute UTC deadline: midnight on Jan 1, 2027 in Miami (EST),
   so every visitor reaches zero at the exact same global instant. */
const launchDeadline=Date.parse("2027-01-01T05:00:00Z");
const countdownParts={
  days:document.getElementById("countDays"),
  hours:document.getElementById("countHours"),
  minutes:document.getElementById("countMinutes"),
  seconds:document.getElementById("countSeconds")
};
const countdownCaption=document.getElementById("countdownCaption");
function updateLaunchCountdown(){
  const remaining=Math.max(0,launchDeadline-Date.now());
  const totalSeconds=Math.floor(remaining/1000);
  const values={
    days:Math.floor(totalSeconds/86400),
    hours:Math.floor((totalSeconds%86400)/3600),
    minutes:Math.floor((totalSeconds%3600)/60),
    seconds:totalSeconds%60
  };
  Object.entries(countdownParts).forEach(([unit,element])=>{
    if(element)element.textContent=String(values[unit]).padStart(2,"0");
  });
  if(remaining===0&&countdownCaption)countdownCaption.textContent="STYLO HA LLEGADO · BIENVENIDO";
}
if(countdownParts.days){
  updateLaunchCountdown();
  window.setInterval(updateLaunchCountdown,1000);
}
