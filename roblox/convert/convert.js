// turns the web game's rules (engine.js) into Roblox code. node convert.js engine.js Engine.luau
// Lists keep JS order but count from 1, so every number used as a key is shifted by one. JS truth rules (0 and "" count as false) go through T()
const A=require('acorn'),fs=require('fs');const[,,IN,OUT]=process.argv;const src=fs.readFileSync(IN,'utf8').replace(/^if\(typeof module.*$/m,m=>'EXPORTS('+m.slice(m.indexOf('{'),m.lastIndexOf('}')+1)+');'),ast=A.parse(src,{ecmaVersion:2023});
const RES=new Set('and break do else elseif end false for function if in local nil not or repeat return then true until while continue type'.split(' '));let tmp=0;const ID=n=>{n=n.replace(/\$/g,'_S');return RES.has(n)?n+'_':n},KEY=k=>/^[A-Za-z_]\w*$/.test(k)&&!RES.has(k)?k:null;
const q=s=>'"'+s.replace(/\\/g,'\\\\').replace(/"/g,'\\"').replace(/\n/g,'\\n')+'"';
const BOOLM=new Set(['includes','some','every','has']);
const isB=n=>n.type==='UnaryExpression'&&n.operator==='!'||n.type==='BinaryExpression'&&/^([<>]=?|[!=]==?)$/.test(n.operator)||n.type==='Literal'&&typeof n.value==='boolean'||n.type==='LogicalExpression'&&isB(n.left)&&isB(n.right)||n.type==='CallExpression'&&n.callee.type==='MemberExpression'&&BOOLM.has(n.callee.property.name);
const isN=n=>n.type==='Literal'&&typeof n.value==='number'||n.type==='UnaryExpression'&&n.operator==='-'||n.type==='BinaryExpression'&&/^[-*/%]$/.test(n.operator)||n.type==='MemberExpression'&&(n.property.name==='length'||n.property.name==='size'||n.object.name==='RULES')||n.type==='CallExpression'&&n.callee.type==='MemberExpression'&&n.callee.object.name==='Math';
const isS=n=>n.type==='Literal'&&typeof n.value==='string'||n.type==='TemplateLiteral'||n.type==='BinaryExpression'&&n.operator==='+'&&(isS(n.left)||isS(n.right));
const pure=n=>{switch(n.type){case'Identifier':case'Literal':return true;case'MemberExpression':return pure(n.object)&&(!n.computed||pure(n.property));case'UnaryExpression':return n.operator!=='delete'&&pure(n.argument);case'BinaryExpression':case'LogicalExpression':return pure(n.left)&&pure(n.right)}return false};
// condition: a Luau truth value
function C(n){if(n.type==='LogicalExpression')return`(${C(n.left)} ${n.operator==='&&'?'and':'or'} ${C(n.right)})`;if(n.type==='UnaryExpression'&&n.operator==='!')return`(not ${C(n.argument)})`;if(isB(n))return X(n);return`j_T(${X(n)})`}
const Q=n=>n.type==='ObjectExpression'?n.properties.every(p=>p.type==='Property'):false;
function obj(n){const parts=[];let cur=[],ks=[];const flush=()=>{if(cur.length)parts.push(`j_OBJ({ ${cur.join(', ')} }, { ${ks.join(', ')} })`);cur=[];ks=[]};
 for(const p of n.properties){if(p.type==='SpreadElement'){flush();parts.push(X(p.argument));continue}let k;if(p.computed){k=`j_K(${X(p.key)})`;cur.push(`[${k}] = ${X(p.value)}`);ks.push(k);continue}k=p.key.type==='Identifier'?p.key.name:p.key.value;if(typeof k==='number')cur.push(`[${k+1}] = ${X(p.value)}`),ks.push(k+1);else cur.push(`${KEY(k)||'['+q(k)+']'} = ${X(p.value)}`),ks.push(q(k))}
 const only=!parts.length;flush();if(!parts.length)return'{}';return n.properties.some(p=>p.type==='SpreadElement')?`j_MERGE(${parts.join(', ')})`:parts[0]}
const list=a=>{if(!a.some(e=>e.type==='SpreadElement'))return`{ ${a.map(X).join(', ')} }`;const o=[];let c=[];for(const e of a)if(e.type==='SpreadElement'){if(c.length)o.push(`{ ${c.join(', ')} }`),c=[];o.push(X(e.argument))}else c.push(X(e));if(c.length)o.push(`{ ${c.join(', ')} }`);return`j_CAT(${o.join(', ')})`};
function mem(n){if(n.type!=='MemberExpression')return ID(n.name);const o=/^(Identifier|MemberExpression|CallExpression)$/.test(n.object.type)?X(n.object):`(${X(n.object)})`;if(!n.computed){const k=n.property.name;return KEY(k)?`${o}.${k}`:`${o}[${q(k)}]`}if(n.property.type==='Literal'&&typeof n.property.value==='number')return`${o}[${n.property.value+1}]`;if(isS(n.property))return`${o}[${X(n.property)}]`;return`${o}[j_K(${X(n.property)})]`}
const lowers=n=>n.type==='AssignmentExpression'||n.type==='UpdateExpression'||n.type==='UnaryExpression'&&n.operator==='delete';
const WR=b=>`(function() ${b} end)()`;
function X(n){switch(n.type){
 case'Identifier':return n.name==='undefined'?'nil':n.name==='Infinity'?'math.huge':ID(n.name);
 case'Literal':return n.value===null?'nil':typeof n.value==='string'?q(n.value):String(n.value);
 case'TemplateLiteral':return'('+n.quasis.map((s,i)=>[q(s.value.cooked),n.expressions[i]&&`j_STR(${X(n.expressions[i])})`]).flat().filter(Boolean).join(' .. ')+')';
 case'MemberExpression':if(n.property.name==='length'&&!n.computed)return`#${n.object.type==='Identifier'||n.object.type==='MemberExpression'?X(n.object):'('+X(n.object)+')'}`;if(n.property.name==='size'&&!n.computed)return`${X(n.object)}.n`;return n.object.type==='ArrayExpression'||n.object.type==='ObjectExpression'?mem(n):mem(n);
 case'UnaryExpression':if(n.operator==='!')return C(n);if(n.operator==='-')return`-${X(n.argument)}`;if(n.operator==='+')return`j_NUM(${X(n.argument)})`;break;
 case'BinaryExpression':{const l=X(n.left),r=X(n.right),o=n.operator;if(o==='==='||o==='==')return`(${l} == ${r})`;if(o==='!=='||o==='!=')return`(${l} ~= ${r})`;if(/^[<>]/.test(o)){if(isN(n.left)&&isN(n.right))return`(${l} ${o} ${r})`;return o==='<'?`j_LT(${l}, ${r})`:o==='>'?`j_LT(${r}, ${l})`:o==='<='?`j_LE(${l}, ${r})`:`j_LE(${r}, ${l})`}if(o==='+'&&isS(n))return`(j_STR(${l}) .. j_STR(${r}))`;const alv=e=>e.type==='MemberExpression'&&e.property.name==='alive';if(o==='-'&&(alv(n.left)||alv(n.right)))return`(j_BN(${l}) - j_BN(${r}))`;const w=e=>isB(e)?`j_BN(${X(e)})`:e.type==='MemberExpression'||e.type==='Identifier'||e.type==='LogicalExpression'?null:X(e);if(o==='+')return`(${isB(n.left)?w(n.left):l} + ${isB(n.right)?w(n.right):r})`;return`(${isB(n.left)?w(n.left):l} ${o} ${isB(n.right)?w(n.right):r})`}
 case'LogicalExpression':{const a=n.operator==='&&';if(isB(n.left))return`(${X(n.left)} ${a?'and':'or'} ${X(n.right)})`;if(pure(n.left)){const l=X(n.left);return a?`(if j_T(${l}) then ${X(n.right)} else ${l})`:`(if j_T(${l}) then ${l} else ${X(n.right)})`}return`${a?'j_AND':'j_OR'}(${X(n.left)}, function() return ${X(n.right)} end)`}
 case'ConditionalExpression':return`(if ${C(n.test)} then ${X(n.consequent)} else ${X(n.alternate)})`;
 case'ArrayExpression':return list(n.elements);case'ObjectExpression':return obj(n);
 case'ArrowFunctionExpression':case'FunctionExpression':return fn(n);
 case'NewExpression':return`new${n.callee.name}(${n.arguments.map(X).join(', ')})`;
 case'SequenceExpression':return WR(n.expressions.slice(0,-1).map(E).join('; ')+'; return '+X(n.expressions.at(-1)));
 case'AssignmentExpression':{if(n.left.type.includes('Pattern'))break;return WR(E(n)+' return '+X(n.left))}
 case'UpdateExpression':return n.prefix?WR(E(n)+' return '+X(n.argument)):WR(`local v_ = ${X(n.argument)} ${E(n)} return v_`);
 case'CallExpression':{const c=n.callee,sp=n.arguments.some(a=>a.type==='SpreadElement'),as=sp?`table.unpack(${list(n.arguments)})`:n.arguments.map(X2).join(', ');if(c.type==='MemberExpression'&&!c.computed){const o=c.object,k=c.property.name;if(k==='filter'&&n.arguments[0].name==='Boolean')return o.type==='ArrayExpression'?`j_KEEP(${o.elements.length}, ${o.elements.map(X).join(', ')})`:`j_M.filter(${X(o)}, j_T)`;
   if(o.type==='Identifier'&&o.name==='Math'){const m={round:'j_ROUND',random:'math.random'}[k]||'math.'+k;return`${m}(${as})`}
   if(o.type==='Identifier'&&o.name==='Object')return`j_M.${k}(${as})`;if(o.type==='Identifier'&&o.name==='JSON')return k==='parse'?`j_COPY(${as})`:as;if(o.name==='Array')return`j_M.from(${as})`;
   if(k==='push'&&n.arguments.length===1&&!sp)return`j_PUSH(${X(o)}, ${as})`;return`j_M.${k}(${X(o)}${as?', '+as:''})`}
  return`${c.type==='Identifier'||c.type==='MemberExpression'?X(c):'('+X(c)+')'}(${as})`}}
 throw Error('expr '+n.type+' '+(n.operator||'')+' '+src.slice(n.start,n.start+80))}
const X2=X;
// destructuring
function pat(p,v,decl,o){if(p.type==='Identifier'){o.push(`${decl?'local ':''}${ID(p.name)} = ${v}`);return}if(p.type==='AssignmentPattern'){const t='d'+ ++tmp;o.push(`local ${t} = ${v}`);pat(p.left,`(if ${t} == nil then ${X(p.right)} else ${t})`,decl,o);return}
 if(p.type==='MemberExpression'){o.push(`${X(p)} = ${v}`);return}let s=v;if(!/^\w+$/.test(v)){s='d'+ ++tmp;o.push(`local ${s} = ${v}`)}if(p.type==='ArrayPattern')p.elements.forEach((e,i)=>e&&pat(e,`${s}[${i+1}]`,decl,o));else for(const e of p.properties)pat(e.value,`${s}.${e.key.name}`,decl,o)}
function fn(n,name){const ps=[],pre=[];n.params.forEach((p,i)=>{if(p.type==='Identifier')ps.push(ID(p.name));else if(p.type==='AssignmentPattern'&&p.left.type==='Identifier'){const k=ID(p.left.name);ps.push(k);pre.push(`if ${k} == nil then ${k} = ${X(p.right)} end`)}else if(p.type==='RestElement'){ps.push('...');pre.push(`local ${ID(p.argument.name)} = { ... }`)}else{const t='a'+ ++tmp;ps.push(t);pat(p,t,true,pre)}});
 const b=n.body.type==='BlockStatement'?B(n.body.body):lowers(n.body)?E(n.body)+' return '+X(n.body.left||n.body.argument):`return ${X(n.body)}`;return`function${name?' '+name:''}(${ps.join(', ')}) ${pre.join('; ')}${pre.length?'\n':' '}${b} end`}
// an expression used as a statement
function E(n){switch(n.type){
 case'AssignmentExpression':{if(n.left.type==='ArrayPattern'||n.left.type==='ObjectPattern'){const o=[];pat(n.left,X(n.right),false,o);return`do ${o.join('; ')} end`}const l=X(n.left);if(n.operator==='=')return n.right.type==='AssignmentExpression'?E(n.right)+`; ${l} = ${X(n.right.left)}`:`${l} = ${X(n.right)}`;const o=n.operator.slice(0,-1);return o==='+'&&isS(n.right)?`${l} ..= j_STR(${X(n.right)})`:`${l} ${o}= ${isB(n.right)?'j_BN('+X(n.right)+')':X(n.right)}`}
 case'UpdateExpression':return`${X(n.argument)} ${n.operator[0]}= 1`;
 case'UnaryExpression':if(n.operator==='delete')return`${X(n.argument)} = nil`;break;
 case'ConditionalExpression':return`if ${C(n.test)} then ${E(n.consequent)} else ${E(n.alternate)} end`;
 case'LogicalExpression':return`if ${n.operator==='&&'?C(n.left):'not '+C(n.left)} then ${E(n.right)} end`;
 case'SequenceExpression':return n.expressions.map(E).join('; ');
 case'CallExpression':return X(n)}
 return`local _ = ${X(n)}`}
const hasF=n=>{let f=false;const go=x=>{if(!x||f||typeof x!=='object')return;if(Array.isArray(x))return x.forEach(go);if(x.type&&/Function/.test(x.type)){f=true;return}for(const k in x)if(k!=='start'&&k!=='end')go(x[k])};go(n);return f};
function B(L,top){const pre=new Set,o=[];
 // names that a function in the same block might use before they are set are declared first
 for(const s of L)if(s.type==='FunctionDeclaration')pre.add(ID(s.id.name));else if(s.type==='VariableDeclaration'&&(top||L.some(z=>hasF(z))))for(const d of s.declarations){const g=p=>{if(p.type==='Identifier')pre.add(ID(p.name));else if(p.type==='ArrayPattern')p.elements.forEach(e=>e&&g(e));else if(p.type==='ObjectPattern')p.properties.forEach(e=>g(e.value));else if(p.type==='AssignmentPattern')g(p.left)};g(d.id)}
 if(pre.size)o.push('local '+[...pre].join(', '));for(const s of L)if(s.type==='FunctionDeclaration')o.push(`${fn(s,ID(s.id.name))}`);for(const s of L)if(s.type!=='FunctionDeclaration'){o.push(S(s,pre));if(/^(Return|Break|Continue)/.test(s.type))break}return o.join('\n')}
const body=n=>n.type==='BlockStatement'?B(n.body):B([n]);
function S(n,pre=new Set){switch(n.type){
 case'VariableDeclaration':{const o=[];for(const d of n.declarations){if(!d.init){if(!pre.has(ID(d.id.name)))o.push(`local ${ID(d.id.name)}`);else o.push(`${ID(d.id.name)} = nil`);continue}pat(d.id,X(d.init),!(d.id.type==='Identifier'?pre.has(ID(d.id.name)):[...pre].length&&names(d.id).every(k=>pre.has(k))),o)}return o.join('\n')}
 case'ExpressionStatement':if(n.expression.type==='CallExpression'&&n.expression.callee.name==='EXPORTS')return'return { '+n.expression.arguments[0].properties.map(p=>`${p.key.name} = ${ID(p.value.name)}`).join(', ')+' }';return E(n.expression)+';';
 case'ReturnStatement':if(n.argument&&lowers(n.argument)){return E(n.argument)+'\nreturn '+X(n.argument.left||n.argument.argument)}if(n.argument&&n.argument.type==='SequenceExpression')return n.argument.expressions.slice(0,-1).map(E).join('; ')+'\nreturn '+X(n.argument.expressions.at(-1));return n.argument?`return ${X(n.argument)}`:'return';
 case'IfStatement':return`if ${C(n.test)} then\n${body(n.consequent)}\n${n.alternate?'else\n'+body(n.alternate)+'\n':''}end`;
 case'BlockStatement':return`do\n${B(n.body)}\nend`;
 case'ForOfStatement':{const o=[];const d=n.left.declarations[0].id;let v;if(d.type==='Identifier')v=ID(d.name);else{v='e'+ ++tmp;pat(d,v,true,o)}return`for _, ${v} in j_ITER(${X(n.right)}) do\n${o.join('\n')}\n${body(n.body)}\nend`}
 case'ForInStatement':{const nm=n.left.type==='VariableDeclaration'?null:ID(n.left.name),v=nm?'k_':ID(n.left.declarations[0].id.name);return`for _, ${v} in j_M.keys(${X(n.right)}) do\n${nm?nm+' = k_\n':''}${body(n.body)}\nend`}
 case'WhileStatement':return`while ${C(n.test)} do\n${body(n.body)}\nend`;
 case'BreakStatement':return'break';case'ContinueStatement':return'continue';case'EmptyStatement':return'';
 case'SwitchStatement':{const v=X(n.discriminant);let o='',f=1;for(const c of n.cases){o+=`${f?'if':'elseif'} ${v} == ${X(c.test)} then\n${B(c.consequent)}\n`;f=0}return o+'end'}
 case'ClassDeclaration':}
 throw Error('stmt '+n.type)}
const names=p=>p.type==='Identifier'?[ID(p.name)]:p.type==='ArrayPattern'?p.elements.filter(Boolean).flatMap(names):p.type==='ObjectPattern'?p.properties.flatMap(e=>names(e.value)):p.type==='AssignmentPattern'?names(p.left):[];
const HEAD=fs.readFileSync(__dirname+'/runtime.luau','utf8');
fs.writeFileSync(OUT,'-- MADE FROM source/src/engine.js by convert/convert.js. Don\'t edit this file: change the web rules and convert again\n'+HEAD+'\n'+B(ast.body,true)+'\n');
