import os, sherpa_onnx as so, soundfile as sf, subprocess, re
D='../kok/kokoro-multi-lang-v1_0/'
L={
'welcome':"Welcome to Snowball Royale!",
'r1':"Alright everyone, pick your target.",
'first':"And that's the first hit of the match!",
'ko0':"And that's a knockout!",'ko1':"Buried! See you in the spring.",'ko2':"Oh, that one hurt. They're out!",
'dko':"A double knockout! Unbelievable!",'tko':"They're all going down at once!",
'block':"What a block! Nothing gets through.",'giant':"Wow, look at the size of that snowball!",
'mirror':"Right back at you! What a reflection!",'blizzard':"It's a blizzard! Everybody, take cover!",
'gift':"A present just landed. Who's feeling brave?",'bump':"They crashed into each other! Nobody gets the present.",
'cocoa':"Hot cocoa! That's an extra life.",'pile':"Jackpot! That's a whole pile of snowballs.",'getmirror':"An ice mirror. Now that's dangerous.",'getblizzard':"No way. They've got the blizzard!",
'final2':"Only two left standing. This is it!",'storm':"It's sudden death! The forts are melting, and there's nowhere left to hide.",
'quiet':"Nobody got hit? Come on, somebody throw something!",
'win':"Victory! You are the snowball champion!",'lose':"And we have a winner! Better luck next time.",'winner':"And we have a winner! What a match!",'draw':"They took each other out! It's a tie!",
'boss':"Look out, everyone. Krampus is here!",'tslam':"He's going to slam the ground. Everybody, block!",'trest':"He's out of breath. Hit him now!",'tguard':"Hold your fire! He's got his horns up.",'tfeast':"He's eating! Hit him before he heals!",
'angry':"Now he's angry. Watch yourselves!",'rage':"He's lost it completely! Finish him, fast!",
'bwin':"You did it! Krampus is buried!",'blose':"Krampus wins this one. Shake it off and try again.",'slam':"What a slam! That shook the whole mountain.",
'p0':"Smooth move! Slid right out of trouble.",'p1':"Good as new! That's a life back.",'p2':"Here comes the charge! Straight through.",'p3':"Sticky fingers! Those snowballs are gone.",'p4':"Look up! Santa's dropping the coal!",'miracle':"It's a Christmas miracle!",'rival':"Santa against Krampus. Oh, this is personal!",'p13':"Something's moving under the ice. Snap, snap!",'shogunin':"A wandering warrior enters the arena. Watch that blade!",'nickin':"Look who it is. Santa just joined the fight!",'p5':"That's not a snowball, that's a boulder!",'p6':"It's a sugar rush! Two at once!",'p7':"Here comes the ice hammer! Look out below!",
'p8':"Oh no. He's got the naughty list, and you're all on it!",
'dboss':"Look up! The ice dragon has found us!",'ticicle':"Look out above! Falling ice will shatter your fort.",'tbeam':"He's taking a deep breath. Block together!",'ttail':"Watch the tail! Don't get caught reloading.",'tfly':"He's in the air! Only a giant snowball can reach him.",'tarmor':"He's locked himself in ice. Crack it open!",
'dangry':"Now he's furious. Stay on your feet!",'drage':"The whole mountain is shaking! Finish him, fast!",'dwin':"You did it! The dragon has fallen!",'dlose':"The dragon wins this one. Rest up, and try again.",'dfell':"He's down! Everyone, hit him now!",'dcrack':"The ice is broken! This is your chance!",'dheld':"What a wall! You held back the storm!",
'p9':"She was never there! That's a snow decoy.",
'p11':"Nothing gets past those eyes! He sees every move.",
'shard':"You found a piece of his crystal!",
'p12':"One strike, as cold as the winter wind!",'shogun':"The ice is broken! The samurai is free!",'shall':"All seven pieces! Krampus is yours now!",
'dig':"Dug out of the snow, and back in the fight!",'twin':"Victory! Your team takes it all!",'tlose':"And that's the match! The other team takes it.",'teamup':"Team battle! Look out for each other.",
'horsein':"Hoofbeats in the dark. The Headless Horseman is here!",'p19':"Here he comes! Hang on to your snowballs!",'headoff':"His head came off, and he's still standing!",
'p23':"Double barrel! That one goes right through the snow!",'p24':"Listen to that roar! Stay out of his way!",'p25':"Out of nowhere! What a pounce!",'p26':"Look at the size of those antlers! He'll catch anything.",'feud':"The Hunter and the grizzly, in the same match? This won't be friendly!",
'stormin':"Do you hear that thunder? The Storm Ram has entered the arena!",'p22':"Here comes the axe! And it's coming back for more!",'woods':"The Hollow Woods. Stay close to the light.",'wave':"Here comes the next wave!",'straw':"The scarecrow is awake. Watch that pitchfork!",'strawmad':"Now he's really angry!",'hollow':"Old Hollow is awake. Hang on to your snowballs!",'hollowmad':"The whole forest is shaking!",'stwin':"Stage clear! The lights are coming home.",'stlose':"The woods got you this time. Try again!",
'kingdom':"The Fallen Kingdom. Mind the shadows.",'gate':"The Gatekeeper! He has never let anybody through!",'gatemad':"Now he's swinging at everything! Stay behind your fort!",'thorn':"The Thorn Queen is awake! Don't let that rose open!",'thornmad':"Her garden is furious! Watch your feet!",'king':"The Corrupt King rises from his throne!",'kingmad':"The crown is cracking! He's not holding back now!",'kingin':"Red lightning! The Corrupt King is here, and he'll make you kneel!",'p37':"Straight down with the trident! And now, they kneel!",'crown':"His crown is broken! And the trident is awake again!",
'rider':"There he is! He's burning every light in the village!",'rideroff':"The pumpkin is off! Hit him now, while he can't see!",'ridermad':"He found another pumpkin, and he's angry!",'ridermad2':"One more pumpkin, bigger than ever. Finish him!",'road':"The Hollow Road. Nobody knows what is waiting out here.",'horseman':"All six pieces! The Headless Horseman rides with you now!",
'pass':"Pass the phone, and no peeking!"}
have={a.split()[0].lower() for a in open('../lex-us.txt') if a.strip()}
print('missing',sorted({w.lower() for x in L.values() for w in re.findall(r"[A-Za-z']+",x)}-have))
if __name__=='__main__':
    t=so.OfflineTts(so.OfflineTtsConfig(model=so.OfflineTtsModelConfig(kokoro=so.OfflineTtsKokoroModelConfig(model=D+'model.onnx',voices=D+'voices.bin',tokens=D+'tokens.txt',data_dir=D+'espeak-ng-data',dict_dir=D+'dict',lexicon='../lex-us.txt'),num_threads=2),max_num_sentences=1))
    for k,x in L.items():
        if os.path.exists(f'v/{k}.mp3'): continue
        a=t.generate(x,sid=16,speed=.96); sf.write('x.wav',a.samples,a.sample_rate)
        subprocess.run(['ffmpeg','-y','-loglevel','error','-i','x.wav','-af','silenceremove=start_periods=1:start_threshold=-48dB:start_silence=0.03,loudnorm=I=-14:TP=-1.5,apad=pad_dur=0.12','-ar','24000','-ac','1','-b:a','72k',f'v/{k}.mp3'],check=True)
