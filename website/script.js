const progress=document.getElementById("progressBar");
const nav=document.getElementById("nav");
const toggle=document.getElementById("menuToggle");
const year=document.getElementById("year");
if(year)year.textContent=new Date().getFullYear();
function updateProgress(){const max=document.documentElement.scrollHeight-window.innerHeight;progress.style.width=(max>0?window.scrollY/max*100:0)+"%";}
window.addEventListener("scroll",updateProgress,{passive:true});updateProgress();
toggle.addEventListener("click",()=>{const open=nav.classList.toggle("open");toggle.setAttribute("aria-expanded",String(open));});
nav.querySelectorAll("a").forEach(link=>link.addEventListener("click",()=>{nav.classList.remove("open");toggle.setAttribute("aria-expanded","false");}));
const items=document.querySelectorAll(".reveal");
if("IntersectionObserver" in window){const observer=new IntersectionObserver(entries=>{entries.forEach(entry=>{if(entry.isIntersecting){entry.target.classList.add("visible");observer.unobserve(entry.target);}});},{threshold:.14,rootMargin:"0px 0px -35px 0px"});items.forEach(item=>observer.observe(item));}else{items.forEach(item=>item.classList.add("visible"));}