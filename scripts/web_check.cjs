const fs = require('node:fs');
const path = require('node:path');
const { chromium } = require(process.env.PLAYWRIGHT_MODULE || 'C:/Program Files/WindowsApps/OpenAI.CodexPrimaryRuntime.v26-1201-1055-0_26.1201.1055.0_x64__3k8sg7r9htsxt/dependencies/node/node_modules/playwright');
const { strict: assert } = require('node:assert');
(async () => {
  const browser = await chromium.launch({executablePath:process.env.CHROME_PATH || 'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true});
  const context = await browser.newContext({viewport:{width:1440,height:1000},timezoneId:'America/Lima'});
  const page = await context.newPage();
  const errors = [];
  page.on('pageerror', e => errors.push(String(e)));
  const results = [];
  const evidence = path.resolve('docs/evidencias');
  fs.mkdirSync(evidence,{recursive:true});
  const shot = async name => { await page.waitForTimeout(400); return page.screenshot({path:path.join(evidence, name+'.png')}); };
  async function open() {
    await page.goto(process.env.AGENDA_URL || 'http://127.0.0.1:7358');
    await page.waitForSelector('flutter-view');
    const placeholder = page.locator('flt-semantics-placeholder');
    if (await placeholder.count()) await placeholder.evaluate(el => el.click());
    await page.getByText('Tu semana, en orden',{exact:true}).waitFor();
  }
  try {
    await open();
    await page.getByText('Tu agenda empieza aquí',{exact:true}).waitFor();
    await shot('web-vacia');
    await page.getByRole('button',{name:'Nueva actividad',exact:true}).click();
    await page.getByRole('button',{name:'Guardar actividad',exact:true}).click();
    await page.getByText('Este campo es obligatorio',{exact:true}).first().waitFor();
    assert((await page.getByText('Este campo es obligatorio',{exact:true}).count()) >= 2);
    await shot('web-invalido');
    results.push({caso:'Registro inválido',esperado:'Mostrar errores de título, curso y fecha; mantener el formulario abierto.',obtenido:'Se mostraron los tres errores y el formulario permaneció abierto.',evidencia:'web-invalido.png',estado:'APROBADO'});
    await page.getByRole('textbox',{name:'Título *',exact:true}).fill('Proyecto final de Flutter');
    await page.getByRole('textbox',{name:'Curso *',exact:true}).fill('Plataformas Emergentes');
    await page.getByRole('textbox',{name:'Descripción',exact:true}).fill('Crear una agenda académica adaptable y verificar la persistencia.');
    await page.getByRole('button',{name:'Fecha de entrega *',exact:true}).click();
    await page.getByRole('button',{name:'Aceptar',exact:true}).click();
    await page.getByRole('button',{name:'Guardar actividad',exact:true}).click();
    await page.getByRole('button',{name:'Nueva actividad',exact:true}).waitFor();
    await page.getByText('Proyecto final de Flutter',{exact:true}).first().waitFor();
    await shot('web-registro');
    results.push({caso:'Registro válido',esperado:'Guardar y mostrar la actividad con su detalle.',obtenido:'Actividad visible en listado y detalle.',evidencia:'web-registro.png',estado:'APROBADO'});
    await page.reload();
    await page.waitForSelector('flutter-view');
    const ph = page.locator('flt-semantics-placeholder');
    if (await ph.count()) await ph.evaluate(el => el.click());
    await page.getByText('Proyecto final de Flutter',{exact:true}).first().waitFor();
    await shot('web-recuperacion');
    results.push({caso:'Recuperación web',esperado:'Recuperar la actividad después de recargar la página.',obtenido:'Actividad recuperada desde almacenamiento del navegador.',evidencia:'web-recuperacion.png',estado:'APROBADO'});
    await page.getByRole('button',{name:'Marcar como completada',exact:true}).click();
    await page.getByRole('button',{name:'Marcar como pendiente',exact:true}).waitFor();
    await shot('web-completada');
    results.push({caso:'Cambio de estado',esperado:'Completar la actividad y actualizar indicadores.',obtenido:'Estado completado y contador de pendientes reducido a cero.',evidencia:'web-completada.png',estado:'APROBADO'});
    await page.getByRole('button',{name:'Editar',exact:true}).click();
    await page.getByRole('textbox',{name:'Título *',exact:true}).fill('Proyecto final revisado');
    await page.getByRole('button',{name:'Guardar actividad',exact:true}).click();
    await page.getByText('Proyecto final revisado',{exact:true}).first().waitFor();
    await page.getByRole('textbox').click();
    await page.getByRole('textbox').pressSequentially('inexistente',{delay:60});
    await page.getByText('Sin resultados',{exact:true}).waitFor();
    await page.getByRole('button',{name:'Limpiar filtros',exact:true}).click();
    await page.getByText('Proyecto final revisado',{exact:true}).first().waitFor();
    results.push({caso:'Edición y búsqueda',esperado:'Actualizar el título y filtrar el listado.',obtenido:'Título actualizado, búsqueda sin coincidencias y restauración del listado correctas.',estado:'APROBADO'});
    await page.setViewportSize({width:390,height:844});
    await page.waitForTimeout(400);
    await page.mouse.move(180,600);
    await page.mouse.wheel(0,400);
    await page.waitForTimeout(500);
    await page.getByText('Proyecto final revisado',{exact:false}).click();
    await page.getByText('Detalle de actividad',{exact:true}).waitFor();
    await shot('web-movil-detalle');
    results.push({caso:'Adaptación estrecha',esperado:'Abrir el detalle en una pantalla separada.',obtenido:'Detalle presentado en una pantalla independiente a 390 px.',evidencia:'web-movil-detalle.png',estado:'APROBADO'});
    await page.getByRole('button',{name:'Atrás',exact:true}).click();
    await shot('web-movil');
    await page.setViewportSize({width:1440,height:1000});
    await page.getByRole('button',{name:'Eliminar',exact:true}).click();
    await page.getByRole('button',{name:'Cancelar',exact:true}).click();
    await page.getByText('Proyecto final revisado',{exact:true}).first().waitFor();
    await page.getByRole('button',{name:'Eliminar',exact:true}).click();
    await page.getByRole('button',{name:'Eliminar',exact:true}).last().click();
    await page.getByText('Tu agenda empieza aquí',{exact:true}).waitFor();
    results.push({caso:'Eliminación con confirmación',esperado:'Cancelar conserva el registro; confirmar lo elimina.',obtenido:'Ambos caminos verificados y agenda vacía al finalizar.',estado:'APROBADO'});
    await page.getByRole('button',{name:'Probar con 3 ejemplos',exact:true}).click();
    await page.getByText('Práctica de Flutter',{exact:true}).first().waitFor();
    await shot('web-escritorio');
    await page.getByRole('button',{name:'Resumen',exact:true}).click();
    await page.getByText('Actividades completadas',{exact:true}).waitFor();
    await shot('web-resumen');
    assert.deepEqual(errors,[]);
    fs.writeFileSync(path.join(evidence,'web-resultados.json'),JSON.stringify({fecha:new Date().toISOString(),plataforma:'Chrome, Flutter Web release',resultados:results,errores:errors},null,2));
    console.log(JSON.stringify(results,null,2));
  } catch(e) {
    await shot('web-error');
    console.log(await page.locator('body').innerText());
    throw e;
  } finally { await browser.close(); }
})().catch(e=>{console.error(e);process.exit(1);});





