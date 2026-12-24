const stage = document.getElementById("stage"), amount = document.getElementById("amount");
const update = () => stage.style.setProperty("--at", `${amount.value}%`);
const drag = (e) => {
  const r = stage.getBoundingClientRect();
  amount.value = (e.clientX - r.left) / r.width * 100;
  update();
};
amount.addEventListener("input", update);
stage.addEventListener("pointerdown", (e) => {
  if (!(e.buttons & 1)) return;
  stage.setPointerCapture(e.pointerId);
  drag(e);
});
stage.addEventListener("pointermove", (e) => { if (e.buttons & 1) drag(e); });
update();
