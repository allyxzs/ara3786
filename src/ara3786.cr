# Ancient Calendars Date Offset Calculator (ARA 3786) - adds days across ancient calendar cycles from a fixed start day-of-year: end day-of-year, years crossed, total hours and weeks
# Local-first Crystal agent: core + CLI + stdlib HTTP server on 127.0.0.1:37860.
require "http/server"
require "json"

module Ara3786
  VERSION         = "0.1.0"
  PORT            = 37860
  NAME_EN         = "Ancient Calendars Date Offset Calculator"
  NAME_PT         = "Calendários antigos · Calculadora de deslocamento de datas"
  NAME_ES         = "Calendarios antiguos · Calculadora de desplazamiento de fechas"
  DEFAULTS        = [15.0, 365.0, 360.0, 24.0]
  VARIANT_FACTORS = [0.85, 1.0, 1.2, 1.45, 0.7]

  # Pure calculation core. Inputs a..d and a mode/variant index (0..4);
  # returns the four headline figures shown in the UI, CLI and API.
  def self.calculate(a : Float64, b : Float64, c : Float64, d : Float64, variant : Int32 = 1) : Array(Float64)
    raise ArgumentError.new("inputs must be >= 0") if [a, b, c, d].any? { |x| x < 0 }
    raise ArgumentError.new("variant must be 0..4") unless (0..4).includes?(variant)
    f = VARIANT_FACTORS[variant]
    eff = b * f
    [c > 0 ? ((a + eff - 1.0) % c) + 1.0 : 0.0, c > 0 ? ((a + eff - 1.0) / c).floor : 0.0, eff * d, eff / 7.0]
  end

  def self.demo : Array(Float64)
    calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], 1)
  end

  def self.result_json(values : Array(Float64)) : String
    JSON.build do |json|
      json.object do
        json.field "agent", "ara3786"
        json.field "name", NAME_EN
        json.field "inputs", DEFAULTS
        json.field "result", values.map { |v| v.round(2) }
      end
    end
  end

  # Deterministic SVG bar chart of the headline figure across the 5 variants.
  def self.grafico_svg : String
    values = (0..4).map { |v| calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], v)[0] }
    max = values.max
    max = 1.0 if max <= 0
    bars = String.build do |io|
      values.each_with_index do |v, i|
        h = (v / max * 180).round(1)
        x = 60 + i * 110
        io << %(<rect x="#{x}" y="#{sprintf("%.1f", 220 - h)}" width="70" height="#{sprintf("%.1f", h)}" rx="8" fill="#e2e8f0"/>)
        io << %(<text x="#{x + 35}" y="245" fill="#e8edf2" font-size="15" text-anchor="middle">#{v.round(2)}</text>)
      end
    end
    <<-SVG
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 270" width="640" height="270">
    <rect width="640" height="270" fill="#0b0f14"/>
    <text x="60" y="36" fill="#f4f6f8" font-size="20" font-family="sans-serif">ARA 3786 - headline figure by variant</text>
    #{bars}</svg>
    SVG
  end

  PAGE = <<-'HTML'
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Ancient Calendars Date Offset Calculator · ARA 3786</title><style>
:root{--acc:#e2e8f0;--bg:#0b0f14;--card:rgba(255,255,255,.055);--line:rgba(255,255,255,.14);--txt:#f4f6f8;--mut:#a7b3c0}
*{box-sizing:border-box}body{margin:0;font-family:system-ui,-apple-system,'Segoe UI',sans-serif;background:radial-gradient(900px 500px at 85% -10%,#e2e8f033,transparent),var(--bg);color:var(--txt);padding:22px}
.wrap{max-width:1120px;margin:0 auto}header,.panel,.hero,.notes{background:var(--card);border:1px solid var(--line);border-radius:26px;padding:24px;backdrop-filter:blur(10px)}
h1{margin:.2em 0;font-size:clamp(26px,4.5vw,44px);line-height:1.05}.tag{color:var(--mut);max-width:62ch}.pill{display:inline-block;border:1px solid var(--acc);color:var(--acc);border-radius:999px;padding:4px 12px;font-size:13px;font-weight:700;letter-spacing:.06em}
.langs{display:flex;gap:8px;flex-wrap:wrap;margin-top:14px}.langs button{background:transparent;color:var(--txt);border:1px solid var(--line);border-radius:999px;padding:7px 16px;cursor:pointer;font-weight:700}.langs button.on{background:var(--acc);color:#10131a;border-color:var(--acc)}
label{display:block;margin:14px 0;color:var(--mut);font-size:14px}input,select{width:100%;margin-top:6px;background:rgba(0,0,0,.35);border:1px solid var(--line);border-radius:14px;color:var(--txt);padding:12px;font-size:17px}
.big{font-size:clamp(44px,8vw,76px);font-weight:850;color:var(--acc);line-height:1}.stats{display:grid;gap:14px;margin-top:16px}.stat{background:rgba(0,0,0,.28);border:1px solid var(--line);border-radius:20px;padding:16px}.stat span{color:var(--mut);font-size:13px;display:block;min-height:2.4em}.stat strong{font-size:28px}
.bar{height:8px;background:rgba(255,255,255,.1);border-radius:99px;margin-top:10px;overflow:hidden}.bar i{display:block;height:100%;background:linear-gradient(90deg,var(--acc),#fff8);width:40%;transition:width .35s}
.notes li{margin:9px 0;color:var(--mut)}footer{color:var(--mut);text-align:center;padding:20px;font-size:14px}.motif{float:right;opacity:.95}
.wrap{display:grid;grid-template-columns:1.2fr .8fr;gap:18px}header{grid-column:1/-1}.stats{grid-template-columns:1fr 1fr}@media(max-width:760px){.wrap{grid-template-columns:1fr}}
</style></head><body><div class="wrap">
<header><div class="motif"><svg viewBox="0 0 120 120" width="110" height="110" role="img" aria-label="column"><path d="M18 24 H102 M26 24 L60 10 L94 24 M30 38 V88 M48 38 V88 M66 38 V88 M84 38 V88 M18 100 H102 M24 88 H96" stroke="#e2e8f0" stroke-width="8" stroke-linecap="round"/></svg></div><span class="pill">ARA 3786 · CRYSTAL</span>
<h1 data-i18n="name"></h1><p class="tag" data-i18n="tag"></p>
<div class="langs"><button data-lang="en">EN</button><button data-lang="pt">PT</button><button data-lang="es">ES</button></div></header>
<section class="panel"><label><span data-i18n="variant"></span><select id="variant"><option value="0" data-i18n="var0"></option><option value="1" data-i18n="var1"></option><option value="2" data-i18n="var2"></option><option value="3" data-i18n="var3"></option><option value="4" data-i18n="var4"></option></select></label><label><span data-i18n="in0"></span><input id="in0" type="number" step="any" min="0" value="15.0"></label><label><span data-i18n="in1"></span><input id="in1" type="number" step="any" min="0" value="365.0"></label><label><span data-i18n="in2"></span><input id="in2" type="number" step="any" min="0" value="360.0"></label><label><span data-i18n="in3"></span><input id="in3" type="number" step="any" min="0" value="24.0"></label></section>
<section class="hero"><span class="pill" data-i18n="result"></span><div class="big" id="big">–</div>
<div class="stats"><div class="stat"><span data-i18n="out0"></span><strong id="out0">–</strong><div class="bar"><i id="bar0"></i></div></div><div class="stat"><span data-i18n="out1"></span><strong id="out1">–</strong><div class="bar"><i id="bar1"></i></div></div><div class="stat"><span data-i18n="out2"></span><strong id="out2">–</strong><div class="bar"><i id="bar2"></i></div></div><div class="stat"><span data-i18n="out3"></span><strong id="out3">–</strong><div class="bar"><i id="bar3"></i></div></div></div></section>
<section class="notes"><h2 data-i18n="notes"></h2><ul><li data-i18n="note0"></li><li data-i18n="note1"></li><li data-i18n="note2"></li><li data-i18n="note3"></li></ul>
<p class="tag"><span data-i18n="local"></span> · <span data-i18n="api"></span>: <code>/api/health</code> <code>/api/demo</code> <code>POST /api/calculate</code></p></section>
</div><footer>ARA 3786 · Ancient Calendars · 127.0.0.1:37860</footer>
<script>
var I18N={"en": {"tag": "adds days across ancient calendar cycles from a fixed start day-of-year: end day-of-year, years crossed, total hours and weeks", "calc": "Calculate", "variant": "Mode / variant", "result": "Result", "notes": "Time notes", "local": "Local-first · no account · nothing leaves this machine", "api": "API on this port", "demo": "Deterministic demo", "name": "Ancient Calendars Date Offset Calculator", "in0": "Start day-of-year (fixed demo: 15 = Jan 15)", "out0": "End day-of-year", "in1": "Days to add", "out1": "Year boundaries crossed", "in2": "Year length (365 or 366)", "out2": "Total hours added", "in3": "Hours per day", "out3": "Weeks added", "var0": "Light rhythm", "var1": "Standard", "var2": "Intense stretch", "var3": "Marathon pace", "var4": "Recovery", "note0": "Day-of-year 15 is January 15 in any year; the demo date is fixed on purpose.", "note1": "Leap years have 366 days: February 29 shifts every later day-of-year by one.", "note2": "Weeks added ignore month lengths; months are not four weeks.", "note3": "Historical calendars differ: this is proleptic Gregorian-style counting, stated plainly."}, "pt": {"tag": "soma dias em ciclos de calendários antigos a partir de um dia do ano inicial fixo: dia do ano final, anos cruzados, horas totais e semanas", "calc": "Calcular", "variant": "Modo / variante", "result": "Resultado", "notes": "Notas de tempo", "local": "Local e privado · sem conta · nada sai desta máquina", "api": "API nesta porta", "demo": "Demo determinística", "name": "Calendários antigos · Calculadora de deslocamento de datas", "in0": "Dia do ano inicial (demo fixa: 15 = 15 jan)", "out0": "Dia do ano final", "in1": "Dias a somar", "out1": "Viradas de ano cruzadas", "in2": "Duração do ano (365 ou 366)", "out2": "Horas totais somadas", "in3": "Horas por dia", "out3": "Semanas somadas", "var0": "Ritmo leve", "var1": "Padrão", "var2": "Trecho intenso", "var3": "Ritmo maratona", "var4": "Recuperação", "note0": "Dia do ano 15 é 15 de janeiro em qualquer ano; a data da demo é fixa de propósito.", "note1": "Anos bissextos têm 366 dias: 29 de fevereiro desloca todo dia do ano seguinte em um.", "note2": "Semanas somadas ignoram a duração dos meses; mês não é quatro semanas.", "note3": "Calendários históricos diferem: isto é contagem gregoriana proléptica, dita claramente."}, "es": {"tag": "suma días en ciclos de calendarios antiguos desde un día del año inicial fijo: día del año final, años cruzados, horas totales y semanas", "calc": "Calcular", "variant": "Modo / variante", "result": "Resultado", "notes": "Notas de tiempo", "local": "Local y privado · sin cuenta · nada sale de esta máquina", "api": "API en este puerto", "demo": "Demo determinista", "name": "Calendarios antiguos · Calculadora de desplazamiento de fechas", "in0": "Día del año inicial (demo fija: 15 = 15 ene)", "out0": "Día del año final", "in1": "Días a sumar", "out1": "Cambios de año cruzados", "in2": "Duración del año (365 o 366)", "out2": "Horas totales sumadas", "in3": "Horas por día", "out3": "Semanas sumadas", "var0": "Ritmo leve", "var1": "Estándar", "var2": "Tramo intenso", "var3": "Ritmo maratón", "var4": "Recuperación", "note0": "El día del año 15 es el 15 de enero en cualquier año; la fecha de la demo es fija a propósito.", "note1": "Los años bisiestos tienen 366 días: el 29 de febrero desplaza cada día del año posterior en uno.", "note2": "Las semanas sumadas ignoran la duración de los meses; un mes no son cuatro semanas.", "note3": "Los calendarios históricos difieren: esto es conteo gregoriano proléptico, dicho claramente."}};
var FACTORS=[0.85,1.0,1.2,1.45,0.7];
function compute(a,b,c,d,f){var eff=b*f;return[c?((a+eff-1)%c)+1:0,c?Math.floor((a+eff-1)/c):0,eff*d,eff/7];}
function fmt(x){return (Math.round(x*100)/100).toLocaleString(undefined,{maximumFractionDigits:2});}
function run(){var v=[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;});
var f=FACTORS[parseInt(document.getElementById('variant').value,10)];
var r=compute(v[0],v[1],v[2],v[3],f);var mx=Math.max.apply(null,r.map(Math.abs).concat([1]));
document.getElementById('big').textContent=fmt(r[0]);
r.forEach(function(x,j){document.getElementById('out'+j).textContent=fmt(x);
document.getElementById('bar'+j).style.width=Math.min(100,Math.abs(x)/mx*100)+'%';});}
function setLang(l){if(!I18N[l])l='en';document.documentElement.lang=l==='pt'?'pt-BR':l;
try{localStorage.setItem('ara3786-lang',l);}catch(e){}
document.querySelectorAll('[data-i18n]').forEach(function(el){var k=el.getAttribute('data-i18n');
if(I18N[l][k])el.textContent=I18N[l][k];});
document.querySelectorAll('[data-lang]').forEach(function(b){b.classList.toggle('on',b.getAttribute('data-lang')===l);});}
document.querySelectorAll('[data-lang]').forEach(function(b){b.addEventListener('click',function(){setLang(b.getAttribute('data-lang'));});});
[0,1,2,3].forEach(function(j){document.getElementById('in'+j).addEventListener('input',run);});
document.getElementById('variant').addEventListener('change',run);
document.getElementById('variant').value='1';
var saved='en';try{saved=localStorage.getItem('ara3786-lang')||'en';}catch(e){}
setLang(saved);run();
</script></body></html>
HTML

  def self.serve
    server = HTTP::Server.new do |ctx|
      case {ctx.request.method, ctx.request.path}
      when {"GET", "/"}
        ctx.response.content_type = "text/html; charset=utf-8"
        ctx.response.print PAGE
      when {"GET", "/api/health"}
        ctx.response.content_type = "application/json"
        ctx.response.print %({"ok":true,"agent":"ara3786","port":#{PORT}})
      when {"GET", "/api/demo"}
        ctx.response.content_type = "application/json"
        ctx.response.print result_json(demo)
      when {"POST", "/api/calculate"}
        begin
          body = JSON.parse(ctx.request.body.not_nil!.gets_to_end)
          values = calculate(body["a"].as_f, body["b"].as_f, body["c"].as_f, body["d"].as_f,
            (body["variant"]?.try(&.as_i) || 1))
          ctx.response.content_type = "application/json"
          ctx.response.print result_json(values)
        rescue ex
          ctx.response.status_code = 400
          ctx.response.content_type = "application/json"
          ctx.response.print({"error" => ex.message}.to_json)
        end
      else
        ctx.response.status_code = 404
        ctx.response.print "not found"
      end
    end
    puts "ARA 3786 Ancient Calendars Date Offset Calculator at http://127.0.0.1:#{PORT}"
    server.bind_tcp "127.0.0.1", PORT
    server.listen
  end

  def self.main(args : Array(String))
    lang = "en"
    args = args.reject do |arg|
      if arg.starts_with?("--lang=")
        lang = arg.split("=", 2)[1]
        true
      else
        false
      end
    end
    case args[0]?
    when "demo", nil
      name = {"pt" => NAME_PT, "es" => NAME_ES}.fetch(lang, NAME_EN)
      puts name
      puts result_json(demo)
    when "calculate"
      nums = args[1, 4].map(&.to_f)
      variant = args[5]?.try(&.to_i) || 1
      puts result_json(calculate(nums[0], nums[1], nums[2], nums[3], variant))
    when "grafico"
      path = args[1]? || "assets/grafico.svg"
      File.write(path, grafico_svg)
      puts "wrote #{path}"
    when "serve"
      serve
    when "--version", "version"
      puts "ara3786 #{VERSION}"
    else
      puts "usage: ara3786 [demo|calculate A B C D [VARIANT]|grafico [PATH]|serve|--version] [--lang=en|pt|es]"
    end
  end
end
