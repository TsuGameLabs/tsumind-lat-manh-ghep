// fallback: ensure 'Bảng xếp hạng' opens even before module finishes initializing
(function(){
  try{
    const btn = document.getElementById('btnShowHighscores');
    if(!btn) return;
    btn.addEventListener('click', function(e){
      try{
        const modal = document.getElementById('completeModal');
        if(!modal) return;
        // if module rendered content later, this will be harmless
        modal.style.display = 'flex';
        requestAnimationFrame(()=>modal.classList.add('show'));
        setTimeout(()=>{ modal.classList.add('show'); modal.style.display = 'flex'; }, 120);
      }catch(err){}
    });
  }catch(e){}
})();
