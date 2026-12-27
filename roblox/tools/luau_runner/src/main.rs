use mlua::prelude::*;use std::{env,fs,path::PathBuf};
// runs a Luau file, with require("name") loading name.luau from the folders given after it
fn main()->LuaResult<()>{let a:Vec<String>=env::args().collect();let l=Lua::new();let dirs:Vec<PathBuf>=a[2..].iter().map(PathBuf::from).collect();
 let g=l.globals();let c=l.create_table()?;let r=l.create_function(move|l,n:String|{if let Ok(v)=c.get::<LuaValue>(n.clone()){if !v.is_nil(){return Ok(v)}}for d in &dirs{let p=d.join(format!("{n}.luau"));if p.exists(){let v:LuaValue=l.load(fs::read_to_string(&p).unwrap()).set_name(format!("@{}",p.display())).eval()?;c.set(n.clone(),v.clone())?;return Ok(v)}}Err(LuaError::runtime(format!("no module {n}")))})?;g.set("req",r)?;
 // syntax check only: lua --check files
 if a[1]=="--check"{for f in &a[2..]{match l.load(fs::read_to_string(f).unwrap()).set_name(format!("@{f}")).into_function(){Ok(_)=>println!("ok {f}"),Err(e)=>println!("BAD {e}")}}return Ok(())}
 if let Err(e)=l.load(fs::read_to_string(&a[1]).unwrap()).set_name(format!("@{}",a[1])).exec(){eprintln!("{e}");std::process::exit(1)}Ok(())}
