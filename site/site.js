const stage = document.getElementById("stage"), amount = document.getElementById("amount");
const update = () => stage.style.setProperty("--at", `${amount.value}%`);
const drag = (e) => {
  const r = stage.getBoundingClientRect();
  amount.value = (e.clientX - r.left) / r.width * 100;
  update();
};
amount.addEventListener("input", update);
stage.addEventListener("pointerdown", (e) => { stage.setPointerCapture(e.pointerId); drag(e); });
stage.addEventListener("pointermove", (e) => { if (e.buttons) drag(e); });
update();

const film = document.getElementById("film"), pause = document.getElementById("pause");
pause.addEventListener("click", () => (film.paused ? film.play() : film.pause()));
const label = () => { pause.textContent = film.paused ? "Play video" : "Pause video"; };
for (const type of ["play", "pause"]) film.addEventListener(type, label);
label();
