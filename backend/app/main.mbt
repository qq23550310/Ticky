///|
async fn main {
  let backend = @todo.Backend()
  @proton.asset("Ticky", "frontend/dist/index.html", width=1200, height=760)
  ..config(@proton.load_config())
  ..single_instance()
  ..commands(fn(registrar) raise { backend.register_commands(registrar) })
  ..setup_window(context => {
    let id = backend.attach(context)
    context.add_cleanup(() => backend.detach(id))
  })
  .run_or_abort()
}
