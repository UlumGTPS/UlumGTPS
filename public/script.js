const products = [
  {id:1,name:"GTPS Starter Pack",price:49000,icon:"🎮",tag:"STARTER",desc:"Paket file untuk memulai server gaming kamu."},
  {id:2,name:"GTPS Premium Pack",price:99000,icon:"⚡",tag:"PREMIUM",desc:"Paket premium dengan file dan konfigurasi pilihan."},
  {id:3,name:"GTPS Ultimate Bundle",price:149000,icon:"👾",tag:"ULTIMATE",desc:"Bundle lengkap untuk kebutuhan GTPS tingkat lanjut."}
];

let cart = JSON.parse(localStorage.getItem("ulumCart") || "[]");
const rupiah = n => new Intl.NumberFormat("id-ID",{style:"currency",currency:"IDR",maximumFractionDigits:0}).format(n);

function renderProducts(){
  document.getElementById("productsGrid").innerHTML = products.map(p=>`
    <article class="product">
      <div class="product-img">${p.icon}</div>
      <div class="product-body">
        <span class="tag">${p.tag}</span>
        <h3>${p.name}</h3>
        <p>${p.desc}</p>
        <div class="price">${rupiah(p.price)}</div>
        <button class="primary-btn add" onclick="addToCart(${p.id})">+ Tambah ke Keranjang</button>
      </div>
    </article>`).join("");
}
function save(){localStorage.setItem("ulumCart",JSON.stringify(cart));renderCart()}
function addToCart(id){if(!cart.includes(id))cart.push(id);save();openCart()}
function removeFromCart(id){cart=cart.filter(x=>x!==id);save()}
function renderCart(){
  const items=products.filter(p=>cart.includes(p.id));
  document.getElementById("cartCount").textContent=items.length;
  document.getElementById("cartItems").innerHTML=items.length?items.map(p=>`
    <div class="cart-item"><div><b>${p.name}</b><small>${rupiah(p.price)}</small></div><button class="remove" onclick="removeFromCart(${p.id})">Hapus</button></div>`).join(""):`<p class="empty">Keranjang masih kosong.</p>`;
  const total=items.reduce((s,p)=>s+p.price,0);
  document.getElementById("cartTotal").textContent=rupiah(total);
  document.getElementById("modalTotal").textContent=rupiah(total);
}
function openCart(){document.getElementById("cartPanel").classList.add("open");document.getElementById("overlay").classList.add("show")}
function closeCart(){document.getElementById("cartPanel").classList.remove("open");document.getElementById("overlay").classList.remove("show")}
document.getElementById("cartBtn").onclick=openCart;
document.getElementById("closeCart").onclick=closeCart;
document.getElementById("overlay").onclick=closeCart;

document.getElementById("checkoutBtn").onclick=()=>{
  if(!cart.length){alert("Keranjang masih kosong.");return}
  closeCart();document.getElementById("checkoutModal").classList.add("show");
};
document.getElementById("closeModal").onclick=()=>document.getElementById("checkoutModal").classList.remove("show");

document.getElementById("checkoutForm").onsubmit=e=>{
  e.preventDefault();
  const name=document.getElementById("buyerName").value.trim();
  const email=document.getElementById("buyerEmail").value.trim();
  document.getElementById("checkoutModal").classList.remove("show");
  document.getElementById("successText").textContent=`Halo ${name}, pesanan untuk ${email} berhasil dibuat. Pada versi produksi, pembayaran akan diverifikasi oleh backend lalu link download aman dikirimkan.`;
  document.getElementById("successModal").classList.add("show");
};
document.getElementById("doneBtn").onclick=()=>{
  document.getElementById("successModal").classList.remove("show");
  cart=[];save();
};
renderProducts();renderCart();
