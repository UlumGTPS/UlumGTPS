const DEFAULT_PRODUCTS = [
  {id:1,name:"Auto Growch(GTFY)",price:15000,icon:"⚡",tag:"PREMIUM",desc:"File gaming pilihan untuk kebutuhan Auto Growch.",download:"download/Auto_Growch_GTFY.lua"},
  {id:2,name:"Vmosgaga(Premium)",price:15000,icon:"🎮",tag:"PREMIUM",desc:"File premium untuk pengalaman gaming yang lebih praktis.",download:"https://www.mediafire.com/file/iar7ncki11f7pkj/base.7z/file"}
];
let products=JSON.parse(localStorage.getItem("ulumProducts")||"null")||DEFAULT_PRODUCTS;
if(products.some(p=>p.id===1)){const p=products.find(p=>p.id===1);if(p && (!p.download || p.download==="Auto_Growch_GTFY.lua")){p.download="download/Auto_Growch_GTFY.lua";localStorage.setItem("ulumProducts",JSON.stringify(products));}}
let cart=JSON.parse(localStorage.getItem("ulumCart")||"[]"),account=JSON.parse(localStorage.getItem("ulumAccount")||"null"),authMode="login";
let adminLogged=localStorage.getItem("ulumAdminLogged")==="1";
let currentOrderId=null;
let orders=JSON.parse(localStorage.getItem("ulumOrders")||"[]");
let selectedStars=0;
let reviews=JSON.parse(localStorage.getItem("ulumReviews")||"[]");
const ADMIN_USER="UlumGTPS", ADMIN_PASS="admin2006";
const rupiah=n=>new Intl.NumberFormat("id-ID",{style:"currency",currency:"IDR",maximumFractionDigits:0}).format(Number(n)||0);
const escapeHTML=v=>String(v??"").replace(/[&<>'"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;',"'":'&#39;','"':'&quot;'}[c]));
function saveProducts(){localStorage.setItem("ulumProducts",JSON.stringify(products));}
function renderProducts(){
  const grid=document.getElementById("productsGrid"); if(!grid)return;
  grid.innerHTML=products.map(p=>`<article class="product"><div class="product-img">${escapeHTML(p.icon||"🎮")}</div><div class="product-body"><span class="tag">${escapeHTML(p.tag||"PRODUCT")}</span><h3>${escapeHTML(p.name)}</h3><p>${escapeHTML(p.desc||"")}</p><div class="price">${rupiah(p.price)}</div><button class="primary-btn add" onclick="addToCart(${p.id})">🛒 Beli Sekarang</button></div></article>`).join("");
}
function saveCart(){localStorage.setItem("ulumCart",JSON.stringify(cart));renderCart()}
function addToCart(id){if(!products.some(p=>p.id===id))return;if(!cart.includes(id))cart.push(id);saveCart();openCart()}
function removeFromCart(id){cart=cart.filter(x=>x!==id);saveCart()}
function renderCart(){
  const items=products.filter(p=>cart.includes(p.id));
  document.getElementById("cartCount").textContent=items.length;
  document.getElementById("cartItems").innerHTML=items.length?items.map(p=>`<div class="cart-item"><div><b>${escapeHTML(p.name)}</b><small>${rupiah(p.price)}</small></div><button class="remove" onclick="removeFromCart(${p.id})">Hapus</button></div>`).join(""):"<p class=\"empty\">Keranjang masih kosong.</p>";
  const total=items.reduce((s,p)=>s+Number(p.price||0),0);
  document.getElementById("cartTotal").textContent=rupiah(total);document.getElementById("modalTotal").textContent=rupiah(total);
}
function openCart(){document.getElementById("cartPanel").classList.add("open");document.getElementById("overlay").classList.add("show")}
function closeCart(){document.getElementById("cartPanel").classList.remove("open");document.getElementById("overlay").classList.remove("show")}
document.getElementById("cartBtn").onclick=openCart;document.getElementById("closeCart").onclick=closeCart;document.getElementById("overlay").onclick=closeCart;
document.getElementById("checkoutBtn").onclick=()=>{
  if(!cart.length){alert("Keranjang masih kosong.");return}
  const total=products.filter(p=>cart.includes(p.id)).reduce((s,p)=>s+Number(p.price||0),0);
  if(total!==15000){alert("QRIS ini menggunakan nominal Rp15.000. Pilih satu produk dengan harga Rp15.000.");return}
  closeCart();document.getElementById("checkoutModal").classList.add("show");
  if(account){document.getElementById("buyerName").value=account.name||"";document.getElementById("buyerEmail").value=account.email||"";}
};
document.getElementById("closeModal").onclick=()=>document.getElementById("checkoutModal").classList.remove("show");
function saveOrders(){localStorage.setItem("ulumOrders",JSON.stringify(orders));renderAdminOrders()}
function makeOrder(){
  const name=document.getElementById("buyerName").value.trim(),email=document.getElementById("buyerEmail").value.trim();
  const items=products.filter(p=>cart.includes(p.id));const total=items.reduce((s,p)=>s+Number(p.price||0),0);
  currentOrderId="UG-"+Date.now().toString().slice(-8);
  orders.push({id:currentOrderId,name,email,items:items.map(p=>p.id),total,status:"pending",createdAt:new Date().toLocaleString("id-ID"),paidAt:null});saveOrders();
  document.getElementById("checkoutModal").classList.remove("show");document.getElementById("qrisOrderId").textContent=currentOrderId;document.getElementById("qrisAmount").textContent=rupiah(total);document.getElementById("qrisModal").classList.add("show");
}
document.getElementById("checkoutForm").onsubmit=e=>{e.preventDefault();makeOrder()};
document.getElementById("closeQris").onclick=()=>document.getElementById("qrisModal").classList.remove("show");
document.getElementById("qrisDone").onclick=()=>{
  document.getElementById("qrisModal").classList.remove("show");
  document.getElementById("successText").textContent="Pembayaran dicatat. Akses download produk tersedia di bawah.";
  const order=orders.find(o=>o.id===currentOrderId), area=document.getElementById("downloadArea"), btn=document.getElementById("downloadBtn");
  const firstId=order?.items?.[0], product=products.find(p=>p.id===firstId);
  if(product&&product.download){btn.href=product.download;btn.textContent="⬇️ Download "+product.name;btn.target=product.download.startsWith("http")?"_blank":"_self";area.style.display="block"}else area.style.display="none";
  document.getElementById("successModal").classList.add("show");
};
document.getElementById("doneBtn").onclick=()=>{document.getElementById("successModal").classList.remove("show");cart=[];saveCart()};

const authModal=document.getElementById("authModal"),authGuest=document.getElementById("authGuest"),authUser=document.getElementById("authUser");
function renderAccount(){document.getElementById("accountLabel").textContent=account?(account.name||"Akun").split(" ")[0]:"Login";authGuest.hidden=!!account;authUser.hidden=!account;if(account){document.getElementById("profileName").textContent=account.name||"Ulum User";document.getElementById("profileEmail").textContent=account.email||""}}
function openAuth(){renderAccount();authModal.classList.add("show")}function closeAuth(){authModal.classList.remove("show")}
document.getElementById("accountBtn").onclick=openAuth;document.getElementById("closeAuth").onclick=closeAuth;
document.getElementById("authSwitch").onclick=()=>{authMode=authMode==="login"?"register":"login";document.getElementById("authTitle").textContent=authMode==="login"?"Login":"Register";document.getElementById("authSubmit").textContent=authMode==="login"?"Login":"Buat Akun";document.getElementById("authName").required=authMode==="register";document.getElementById("authSwitch").textContent=authMode==="login"?"Belum punya akun? Register":"Sudah punya akun? Login"};
document.getElementById("authForm").onsubmit=e=>{e.preventDefault();const name=document.getElementById("authName").value.trim(),email=document.getElementById("authEmail").value.trim().toLowerCase(),password=document.getElementById("authPassword").value;if(authMode==="register"){if(password.length<6){alert("Password minimal 6 karakter.");return}account={name:name||"Ulum User",email,password};localStorage.setItem("ulumAccount",JSON.stringify(account));alert("Akun berhasil dibuat.")}else{const saved=JSON.parse(localStorage.getItem("ulumAccount")||"null");if(!saved||saved.email!==email||saved.password!==password){alert("Email atau password salah.");return}account=saved;alert("Login berhasil.")}renderAccount()};
document.getElementById("logoutBtn").onclick=()=>{account=null;localStorage.removeItem("ulumAccount");authMode="login";document.getElementById("authTitle").textContent="Login";document.getElementById("authSubmit").textContent="Login";document.getElementById("authName").required=false;renderAccount()};

function setStars(n){selectedStars=n;document.querySelectorAll("#starsInput button").forEach(btn=>btn.classList.toggle("selected",Number(btn.dataset.star)<=n))}
document.querySelectorAll("#starsInput button").forEach(btn=>btn.addEventListener("click",()=>setStars(Number(btn.dataset.star))));
function renderReviews(){const list=document.getElementById("reviewList"),count=reviews.length,avg=count?reviews.reduce((a,r)=>a+r.stars,0)/count:0;document.getElementById("avgRating").textContent=count?avg.toFixed(1):"0.0";document.getElementById("avgStars").textContent="★★★★★".split("").map((x,i)=>i<Math.round(avg)?"★":"☆").join("");document.getElementById("reviewCount").textContent=count?`${count} ulasan`:"Belum ada ulasan";list.innerHTML=count?reviews.slice().reverse().map(r=>`<article class="review-card"><div class="review-top"><div><b>${escapeHTML(r.name)}</b><small>${escapeHTML(r.role||"Customer")}</small></div><span class="stars-display">${"★".repeat(r.stars)}${"☆".repeat(5-r.stars)}</span></div><p>${escapeHTML(r.text)}</p><small>${escapeHTML(r.date)}</small></article>`).join(""):"<div class='empty-review'>Belum ada komentar. Jadilah yang pertama!</div>"}
document.getElementById("postReview").onclick=()=>{if(!account){alert("Silakan Login/Register terlebih dahulu.");openAuth();return}if(!selectedStars){alert("Pilih rating 1–5 bintang.");return}const text=document.getElementById("commentText").value.trim();if(!text){alert("Tulis komentar terlebih dahulu.");return}reviews.push({name:account.name||"User",role:"Customer",stars:selectedStars,text,date:new Date().toLocaleDateString("id-ID")});localStorage.setItem("ulumReviews",JSON.stringify(reviews));document.getElementById("commentText").value="";setStars(0);renderReviews();alert("Rating dan komentar berhasil ditambahkan.")};

// ---------------- ADMIN ----------------
function isAdmin(){return adminLogged}
function openAdminLogin(){document.getElementById("adminLoginModal").classList.add("show")}
function closeAdminLogin(){document.getElementById("adminLoginModal").classList.remove("show")}
document.getElementById("adminBtn").onclick=()=>isAdmin()?showAdmin():openAdminLogin();
document.getElementById("closeAdminLogin").onclick=closeAdminLogin;
document.getElementById("adminLoginForm").onsubmit=e=>{e.preventDefault();const u=document.getElementById("adminUsername").value.trim(),p=document.getElementById("adminPassword").value;if(u!==ADMIN_USER||p!==ADMIN_PASS){alert("Username atau password admin salah.");return}adminLogged=true;localStorage.setItem("ulumAdminLogged","1");closeAdminLogin();showAdmin();alert("Login admin berhasil.")};
function showAdmin(){document.getElementById("adminSection").hidden=false;renderAdminProducts();renderAdminOrders();loadQrisSettings();document.getElementById("adminSection").scrollIntoView({behavior:"smooth"})}
function hideAdmin(){adminLogged=false;localStorage.removeItem("ulumAdminLogged");document.getElementById("adminSection").hidden=true}
function renderAdminProducts(){
  const box=document.getElementById("adminProductList");if(!box)return;
  box.innerHTML=products.length?products.map(p=>`<div class="admin-product-row"><div class="meta"><span class="icon">${escapeHTML(p.icon||"🎮")}</span><div><b>${escapeHTML(p.name)}</b><small>${rupiah(p.price)} • ${escapeHTML(p.tag||"PRODUCT")}</small><small>${escapeHTML(p.download||"Link download belum diatur")}</small></div></div><div class="actions"><button class="secondary-btn" onclick="editProduct(${p.id})">✏️ Edit</button><button class="secondary-btn admin-danger" onclick="deleteProduct(${p.id})">🗑️ Hapus</button></div></div>`).join(""):"<p class='admin-note'>Belum ada produk.</p>";
}
function resetProductForm(){document.getElementById("productEditId").value="";document.getElementById("productName").value="";document.getElementById("productPrice").value="";document.getElementById("productIcon").value="🎮";document.getElementById("productTag").value="PREMIUM";document.getElementById("productDesc").value="";document.getElementById("productDownload").value="";document.getElementById("productSubmit").textContent="＋ Tambah Produk";document.getElementById("productCancel").hidden=true}
function editProduct(id){const p=products.find(x=>x.id===id);if(!p)return;document.getElementById("productEditId").value=id;document.getElementById("productName").value=p.name;document.getElementById("productPrice").value=p.price;document.getElementById("productIcon").value=p.icon||"🎮";document.getElementById("productTag").value=p.tag||"PREMIUM";document.getElementById("productDesc").value=p.desc||"";document.getElementById("productDownload").value=p.download||"";document.getElementById("productSubmit").textContent="💾 Simpan Perubahan";document.getElementById("productCancel").hidden=false;document.getElementById("productForm").scrollIntoView({behavior:"smooth",block:"center"})}
function deleteProduct(id){const p=products.find(x=>x.id===id);if(!p)return;if(!confirm(`Hapus produk "${p.name}"?`))return;products=products.filter(x=>x.id!==id);cart=cart.filter(x=>x!==id);saveProducts();saveCart();renderProducts();renderAdminProducts();resetProductForm()}
window.editProduct=editProduct;window.deleteProduct=deleteProduct;
document.getElementById("productForm").onsubmit=e=>{e.preventDefault();if(!isAdmin()){alert("Akses admin diperlukan.");return}const editId=Number(document.getElementById("productEditId").value||0),name=document.getElementById("productName").value.trim(),price=Number(document.getElementById("productPrice").value),icon=document.getElementById("productIcon").value.trim()||"🎮",tag=document.getElementById("productTag").value.trim()||"PREMIUM",desc=document.getElementById("productDesc").value.trim(),download=document.getElementById("productDownload").value.trim();if(!name||!Number.isFinite(price)||price<0){alert("Nama dan harga produk wajib diisi dengan benar.");return}if(editId){const p=products.find(x=>x.id===editId);if(p)Object.assign(p,{name,price,icon,tag,desc,download})}else{products.push({id:Date.now(),name,price,icon,tag,desc,download})}saveProducts();renderProducts();renderCart();renderAdminProducts();resetProductForm();alert(editId?"Produk berhasil diperbarui.":"Produk baru berhasil ditambahkan.")};
document.getElementById("productCancel").onclick=resetProductForm;
function renderAdminOrders(){const box=document.getElementById("adminOrders");if(!box)return;if(!isAdmin()){box.innerHTML="";return}box.innerHTML=orders.length?orders.slice().reverse().map(o=>{const names=o.items.map(id=>products.find(p=>p.id===id)?.name||"Produk").join(", ");const buttons=o.status==="paid"?o.items.map(id=>{const p=products.find(x=>x.id===id);return p?.download?`<a class="download-btn" href="${escapeHTML(p.download)}" target="_blank" rel="noopener">Download ${escapeHTML(p.name)}</a>`:`<span class="download-disabled">Link file belum diatur</span>`}).join(""):`<button class="secondary-btn order-action" onclick="markPaid('${escapeHTML(o.id)}')">Tandai Lunas</button>`;return `<div class="order-row"><div><b>${escapeHTML(o.id)}</b><small>${escapeHTML(o.name)} • ${escapeHTML(o.email)}</small><small>${escapeHTML(names)}</small><small>${escapeHTML(o.createdAt)} • <strong>${escapeHTML(o.status.toUpperCase())}</strong></small></div><div class="order-actions">${buttons}</div></div>`}).join(""):"<p class='admin-note'>Belum ada pesanan.</p>"}
function markPaid(id){const o=orders.find(x=>x.id===id);if(!o)return;o.status="paid";o.paidAt=new Date().toLocaleString("id-ID");saveOrders();alert("Demo: pesanan ditandai LUNAS. Produksi sebaiknya menggunakan webhook payment gateway.")}
window.markPaid=markPaid;
function loadQrisSettings(){const s=JSON.parse(localStorage.getItem("ulumQrisSettings")||"{}");document.getElementById("merchantName").value=s.merchant||"Ulum GTPS";document.getElementById("qrisImageUrl").value=s.image||""}
document.getElementById("saveQrisSettings")?.addEventListener("click",()=>{localStorage.setItem("ulumQrisSettings",JSON.stringify({merchant:document.getElementById("merchantName").value.trim(),image:document.getElementById("qrisImageUrl").value.trim()}));alert("Pengaturan QRIS tersimpan di browser admin.")});

renderProducts();renderCart();renderAccount();renderReviews();
if(adminLogged)showAdmin();
