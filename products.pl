:- encoding(utf8).
:- dynamic product/3, boycotted/1, alternative/2, image/2.
:- discontiguous product/3, boycotted/1, alternative/2, image/2.

%% product(ID, Name, Category)

product(mcdonalds,'McDonald\'s',food).
boycotted(mcdonalds).
alternative(mcdonalds,momen).
alternative(mcdonalds,gad).
image(mcdonalds,'mcdonalds.png').

product(burger_king,'Burger King',food).
boycotted(burger_king).
alternative(burger_king,momen).
alternative(burger_king,gad).
image(burger_king,'burger_king.png').

product(pizza_hut,'Pizza Hut',food).
boycotted(pizza_hut).
alternative(pizza_hut,gad).
image(pizza_hut,'pizza_hut.png').

product(papa_johns,'Papa John\'s',food).
boycotted(papa_johns).
alternative(papa_johns,gad).
image(papa_johns,'papa_johns.png').

product(nestle,'Nestle',food).
boycotted(nestle).
alternative(nestle,edita_molto).
image(nestle,'nestle.png').

product(momen,'Mo\'men',food).
image(momen,'momen.png').

product(gad,'Gad',food).
image(gad,'gad.png').

product(edita_molto,'Edita Molto',food).
image(edita_molto,'edita_molto.png').

product(hohos,'HOHOS',food).
boycotted(hohos).
alternative(hohos, edita_molto).
image(hohos,'hohos.png').

product(tiger, 'Tiger', food).
image(tiger, 'tiger.png').

product(crunch, 'Crunch', food).
image(crunch, 'crunch.png').

product(indomie, 'Indomie', food).
image(indomie, 'indomie.png').

product(chipsy, 'Chipsy', food).
boycotted(chipsy).
alternative(chipsy, tiger).
alternative(chipsy, crunch).
alternative(chipsy, indomie).
image(chipsy, 'chipsy.png').

product(kfc,'KFC',food).
boycotted(kfc).
alternative(kfc,momen).
alternative(kfc,gad).
image(kfc,'kfc.png').

product(dominos,'Domino\'s',food).
boycotted(dominos).
alternative(dominos,gad).
image(dominos,'dominos.png').

product(hardees,'Hardee\'s',food).
boycotted(hardees).
alternative(hardees,momen).
image(hardees,'hardees.png').

product(lays,'Lay\'s',food).
boycotted(lays).
alternative(lays, tiger).
alternative(lays, crunch).
image(lays,'lays.png').

product(oreo,'Oreo',food).
boycotted(oreo).
alternative(oreo,bisco_misr).
image(oreo,'oreo.png').

product(danone,'Danone',food).
boycotted(danone).
alternative(danone,juhayna).
alternative(danone,domty).
image(danone,'danone.png').


product(bisco_misr,'Bisco Misr',food).
image(bisco_misr,'bisco_misr.png').

product(juhayna,'Juhayna',food).
image(juhayna,'juhayna.png').

product(domty,'Domty',food).
image(domty,'domty.png').

product(cook_door,'Cook Door',food).
image(cook_door,'cook_door.png').

product(coca_cola,'Coca-Cola',drinks).
boycotted(coca_cola).
alternative(coca_cola,spiro_spathis).
alternative(coca_cola,v7).
alternative(coca_cola,birell).
image(coca_cola,'coca_cola.png').

product(pepsi,'Pepsi',drinks).
boycotted(pepsi).
alternative(pepsi,spiro_spathis).
alternative(pepsi,v7).
alternative(pepsi,birell).
image(pepsi,'pepsi.png').

product(sodastream,'SodaStream',drinks).
boycotted(sodastream).
alternative(sodastream,spiro_spathis).
alternative(sodastream,baraka).
image(sodastream,'sodastream.png').

product(starbucks,'Starbucks',drinks).
boycotted(starbucks).
alternative(starbucks,abu_auf).
alternative(starbucks,el_arosa).
image(starbucks,'starbucks.png').

product(spiro_spathis,'Spiro Spathis',drinks).
image(spiro_spathis,'spiro_spathis.png').

product(v7,'V7',drinks).
image(v7,'v7.png').

product(el_arosa,'El Arosa Tea',drinks).
image(el_arosa,'el_arosa.png').

product(abu_auf,'Abu Auf Coffee',drinks).
image(abu_auf,'abu_auf.png').

product(nescafe,'Nescafe',drinks).
boycotted(nescafe).
alternative(nescafe,abu_auf).
alternative(nescafe,caro).
image(nescafe,'nescafe.png').

product(costa,'Costa Coffee',drinks).
boycotted(costa).
alternative(costa,abu_auf).
alternative(costa,el_arosa).
image(costa,'costa.png').

product(lipton,'Lipton',drinks).
boycotted(lipton).
alternative(lipton,el_arosa).
image(lipton,'lipton.png').

product(sprite,'Sprite',drinks).
boycotted(sprite).
alternative(sprite,spiro_spathis).
alternative(sprite,v7).
image(sprite,'sprite.png').

product(baraka,'Baraka Water',drinks).
image(baraka,'baraka.png').

product(birell,'Birell',drinks).
image(birell,'birell.png').

product(rani,'Rani',drinks).
boycotted(rani).
alternative(rani, baraka).
alternative(rani, birell).
image(rani,'rani.png').

product(caro,'Caro',drinks).
image(caro,'caro.png').

product(ariel,'Ariel',cleaning).
boycotted(ariel).
alternative(ariel,persil).
alternative(ariel,dixan).
image(ariel,'ariel.png').

product(doritos,'Doritos',food).
boycotted(doritos).
alternative(doritos,tiger).
alternative(doritos,crunch).
alternative(doritos,indomie).
image(doritos,'doritos.png').

product(pringles,'Pringles',food).
boycotted(pringles).
alternative(pringles,tiger).
alternative(pringles,crunch).
image(pringles,'pringles.png').

product(cadbury,'Cadbury',food).
boycotted(cadbury).
alternative(cadbury,bisco_misr).
alternative(cadbury,edita_molto).
image(cadbury,'cadbury.png').


product(schweppes,'Schweppes',drinks).
boycotted(schweppes).
alternative(schweppes,spiro_spathis).
alternative(schweppes,v7).
image(schweppes,'schweppes.png').

product(dettol,'Dettol',cleaning).
boycotted(dettol).
alternative(dettol,pril).
alternative(dettol,sanita).
image(dettol,'dettol.png').


product(fairy,'Fairy',cleaning).
boycotted(fairy).
alternative(fairy,pril).
alternative(fairy,clorox).
image(fairy,'fairy.png').

product(omo,'Omo',cleaning).
boycotted(omo).
alternative(omo,persil).
alternative(omo,dixan).
image(omo,'omo.png').

product(sunlight,'Sunlight',cleaning).
boycotted(sunlight).
alternative(sunlight,pril).
image(sunlight,'sunlight.png').

product(persil,'Persil',cleaning).
image(persil,'persil.png').

product(pril,'Pril',cleaning).
image(pril,'pril.png').

product(dixan,'Dixan',cleaning).
image(dixan,'dixan.png').

product(tide,'Tide',cleaning).
boycotted(tide).
alternative(tide,persil).
alternative(tide,bonux).
image(tide,'tide.png').

product(vim,'Vim',cleaning).
boycotted(vim).
alternative(vim,pril).
alternative(vim,sanita).
image(vim,'vim.png').

product(sanita,'Sanita',cleaning).
image(sanita,'sanita.png').

product(clorox,'Clorox',cleaning).
image(clorox,'clorox.png').

product(bonux,'Bonux',cleaning).
image(bonux,'bonux.png').

product(puma,'Puma',clothes).
boycotted(puma).
alternative(puma,dice).
alternative(puma,defacto).
image(puma,'puma.png').

product(reebok,'Reebok',clothes).
boycotted(reebok).
alternative(reebok,dice).
alternative(reebok,lc_waikiki).
image(reebok,'reebok.png').

product(zara,'Zara',clothes).
boycotted(zara).
alternative(zara,lc_waikiki).
alternative(zara,defacto).
image(zara,'zara.png').

product(hm,'H&M',clothes).
boycotted(hm).
alternative(hm,lc_waikiki).
alternative(hm,defacto).
image(hm,'hm.png').

product(lc_waikiki,'LC Waikiki',clothes).
image(lc_waikiki,'lc_waikiki.png').

product(defacto,'DeFacto',clothes).
image(defacto,'defacto.png').

product(dice,'Dice',clothes).
image(dice,'dice.png').

product(nike,'Nike',clothes).
boycotted(nike).
alternative(nike,dice).
alternative(nike,ravin).
image(nike,'nike.png').

product(adidas,'Adidas',clothes).
boycotted(adidas).
alternative(adidas,dice).
alternative(adidas,concrete).
image(adidas,'adidas.png').

product(skechers,'Skechers',clothes).
boycotted(skechers).
alternative(skechers,lc_waikiki).
alternative(skechers,mobaco).
image(skechers,'skechers.png').

product(ravin,'Ravin',clothes).
image(ravin,'ravin.png').

product(concrete,'Concrete',clothes).
image(concrete,'concrete.png').

product(mobaco,'Mobaco',clothes).
image(mobaco,'mobaco.png').


