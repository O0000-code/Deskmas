"""The final wallpapers: id, picture, Chinese and English name, kind, credit.   python3 collection.py   writes ../build/media/list.json for the app and ../build/sources.json for scripts/pack.swift"""
import json, pathlib
V='work/v4/'; G=V+'wall/'; K=V+'k5/'; R=V+'real/'      # k5: 5184x3360, sharp on a 5K display; the others are 3456x2240
P='work/v8/photos/k5/'      # real photographs, cropped by work/v8/photos/crop.py
MADE='Made with an OpenAI image model.','由 OpenAI 图像模型生成。'
photo=('photo','实拍照片','Photographs','均为实拍照片。除圣诞集市外，均以 CC0 方式发布，可自由使用和分发。','Real photographs, released under CC0, except for the Christmas market.')
art=('painting','名画','Paintings','均已进入公有领域。Dischler 两幅作品的翻拍照片需署名。','In the public domain. The photographs of the two Dischler paintings require attribution.')
draw=('drawing','插画','Illustration',MADE[1],MADE[0]); hand=('craft','手工与材质','Handmade',MADE[1],MADE[0]); quiet=('quiet','极简与深色','Quiet',MADE[1],MADE[0])
code=('code','代码绘制','Drawn by code','由本项目的程序绘制，未使用图像模型。','Drawn by programs in this project, without an image model.')
more=('more','更多生成图片','More generated','由 OpenAI 图像模型生成。部分图片看起来像照片或实物，但并非实拍。','Made with an OpenAI image model. Some look like photographs, but are not.')
SS='https://stocksnap.io/photo/'; WC='https://commons.wikimedia.org/wiki/File:'
def ss(i,zh,en,by,n): return (photo,i,zh,en,P+i,f'{by} · CC0',SS+n)
# Real pictures first, the ones that look most like an image model last.
A=[
 ss('cabin','极光下的小屋','Cabin under the Aurora','Stefan Stefancik','C2T1SICGPF'),ss('goldstar','雪枝上的金色星星','Gold Star on a Snowy Branch','Mary','CUGSGM9HDD'),
 (photo,'market','明斯特的圣诞集市','Christmas Market in Münster',P+'market','Dietmar Rabich · CC BY-SA 4.0 · cropped',WC+'M%C3%BCnster,_Lambertikirchplatz_--_2014_--_4511.jpg'),
 ss('dusk','雪山的傍晚','Mountain at Dusk','Bonnie Moreland','7VK261AREU'),ss('treelights','圣诞树上的灯','Lights on the Tree','Dana Tentis','KOAMLMIPSY'),ss('barn','山谷里的老谷仓','Old Barn in the Valley','Bonnie Moreland','UMZHZTML7N'),
 ss('frost','霜枝与晨光','Frost at First Light','Matt Bango','PHKM6CXBLQ'),ss('lake','湖上的极光','Aurora over the Lake','Vincent Guth','MBYQ4WWXQJ'),ss('sittingroom','窗前的圣诞树','Tree by the Window','Kelly Ishmael','VPGBUDUWJB'),
 ss('squirrel','红松鼠','Red Squirrel','Tricia Gray','KVBCQH3VVC'),ss('frostwood','雾凇林','Frosted Wood','Vincent Guth','X6EAACHM26'),ss('cardinal','枝头的主红雀','Cardinal on a Branch','Tricia Gray','BLCDM06BN5'),
 ss('oaks','雪后的大树','White Trees','Bonnie Moreland','9LE0ATSPNB'),ss('stream','雪原上的小溪','Stream through the Snow','Bonnie Moreland','KHQM0LOE1B'),ss('sprig','街边的云杉枝','Spruce in Town','Mary','XX25WWE1JJ'),ss('curve','一道雪坡','A Curve of Snow','Bob Richards','JEAAIVVLWB'),

 (art,'skating','中央公园滑冰','Central Park, Winter: The Skating Pond',K+'skating','Lyman W. Atwater · Currier & Ives, 1862 · New York Public Library',WC+'Central-Park,_winter._The_skating_pond._New_York_(NYPL_Hades-1803581-1659255).jpg'),
 (art,'larsson','圣诞夜的餐桌','Christmas Eve',R+'larsson','Carl Larsson, 1904',WC+'Julaftonen_av_Carl_Larsson_1904.jpg'),
 (art,'avercamp','冰上一景','A Scene on the Ice',R+'avercamp','Hendrick Avercamp, c. 1625 · National Gallery of Art, Washington',WC+'A_Scene_on_the_Ice.jpg'),
 (art,'magpie','喜鹊','The Magpie',R+'magpie','Claude Monet, 1868–69 · Musée d’Orsay, Paris',WC+'Claude_Monet_-_The_Magpie_-_Google_Art_Project.jpg'),
 (art,'blackforest','黑森林的冬天','Winter in the Black Forest',K+'blackforest','Hermann Dischler, 1909 · Augustinermuseum Freiburg · photo Axel Killian, CC BY 4.0, cropped',WC+'Winter_im_Schwarzwald_-_Hermann_Dischler_-_Augustiner_M_Freiburg.png'),
 (art,'johansen','平安夜绕着树唱歌','Silent Night',K+'johansen','Viggo Johansen, 1891 · Hirschsprung Collection, Copenhagen',WC+'Viggo_Johansen_-_Glade_jul_-_1891_(brightness_increased).jpg'),
 (art,'frozenfirs','结冰的冷杉','Frozen Firs on the Feldberg',K+'frozenfirs','Hermann Dischler, 1923 · Augustinermuseum Freiburg · photo Axel Killian, CC BY 4.0, cropped',WC+'Vereiste_Tannen_am_Feldberg_-_Hermann_Dischler_-_Augustiner_M_Freiburg.png'),
 (art,'winterroad','山村雪路','Winter Landscape in the Mountains',K+'road','Bruno Moras (1883–1939)',WC+'Bruno_Moras_-_Winterlandschaft_im_Gebirge.jpg'),
 (art,'fogfirs','雾里的冷杉','Fir Trees in the Mist',K+'friedrich','Caspar David Friedrich, 1811 · National Gallery, London',WC+'Caspar_David_Friedrich_-_Winterlandschaft_(London).jpg'),

 (draw,'midcentury','五十年代的圣诞树','Midcentury Trees',G+'i_mid'),(draw,'folk','北欧民间花样','Nordic Folk Pattern',G+'t_folk'),(draw,'robin','散步的知更鸟','Robin Taking a Walk',G+'c_robin'),(draw,'skier','滑雪海报','Ski Poster',G+'i_poster'),
 (draw,'onsen','雪夜共伞','Shared Umbrella',G+'n_shinhanga'),(draw,'botanical','知更鸟与冬青','Robin and Holly',G+'i_botanic'),(draw,'lantern','松枝红灯笼','Lantern on the Pine',G+'i_ink'),(draw,'cablecar','缆车与晚霞','Cable Car at Dusk',G+'i_layers'),
 (draw,'dinner','一大家子','Everyone at the Table',G+'n_vector'),(draw,'village','热闹的村子','Busy Village',G+'i_village'),(draw,'harbour','圣诞夜的港口','Harbour on Christmas Eve',G+'n_story'),(draw,'station','雪后的小站','Station after the Snow',G+'i_anime'),(draw,'rooftops','屋顶上的雪橇','Sleigh over the Rooftops',G+'i_roofs'),
 (hand,'papercut','纸雕山谷','Paper Valley',G+'a_paper'),(hand,'potato','土豆印','Potato Prints',G+'g7_potato'),(hand,'cat','头顶圣诞树的猫','Cat with a Tree',G+'g3b_cat'),(hand,'cutouts','剪纸鹿','Cut-out Reindeer',G+'n_cut'),(hand,'quilt','拼布被','Quilt',G+'t_quilt'),(hand,'toys','木头玩具','Wooden Toys',G+'n_toy'),
 (quiet,'lonetree','一棵树','One Tree',G+'p_tree'),(quiet,'wire','灯串绕成的树','Tree of Lights',G+'a_wire'),(quiet,'oled','纯黑与一枝','Black with One Branch',G+'n_oled'),(quiet,'glow','炉火渐变','Firelight',G+'a_grain'),(quiet,'silk','红绿丝光','Red and Green Silk',G+'a_silk'),
 (code,'poster','几何圣诞夜','Geometric Christmas Eve',K+'poster'),(code,'stars','平安夜的真实星空','The Real Sky on Christmas Eve',K+'stars'),(code,'forest','一支红笔','One Red Pen',K+'forest'),(code,'knit','毛衣','Sweater',K+'knit'),(code,'onebit','黑白像素雪橇','One-bit Sleigh',K+'onebit'),
 (more,'road','运圣诞树的红车','Bringing the Tree Home',G+'p_road'),(more,'alps','阿尔卑斯的早晨','Alpine Morning',G+'p_alps'),(more,'berries','结霜的红果','Frosted Berries',G+'p_berries'),(more,'city','亮灯的大街','Avenue of Lights',G+'n_city'),(more,'bokeh','灯影与红球','Lights and a Red Bauble',G+'p_bokeh'),
 (more,'table','橙子、肉桂与核桃','Oranges and Cinnamon',G+'p_table'),(more,'impasto','厚涂广场','Square in Thick Paint',G+'o_oil'),(more,'glass','彩绘玻璃','Stained Glass',G+'n_glass'),(more,'aurora','峡湾极光','Aurora over the Fjord',G+'p_aurora'),(more,'windowseat','窗边的猫','Cat by the Window',G+'i_cosy'),
 (more,'clay','企鹅送星星','Penguins with a Star',G+'a_clay'),(more,'pixeltown','像素小镇','Pixel Town',G+'i_pixel'),(more,'dollhouse','剖开的小屋','Open House',G+'i_iso'),(more,'street','下雪的老街','Snow in the Old Town',G+'p_street'),(more,'train','树下的小火车','Train under the Tree',G+'s_train'),(more,'gingerbread','姜饼小镇','Gingerbread Town',G+'n_ginger'),
]
O=[('文件夹图标','由 OpenAI 图像模型生成，经程序整理成套。','Folder icons','Made with an OpenAI image model, then cut and fitted by a program.'),
 ('声音','由 OpenAI 声音模型生成，均带有其水印。音量、声像和循环由本应用控制。','Sounds','Made with an OpenAI sound model; every clip carries its watermark. Loudness, place and loops are ours.'),
 ('下雪效果','实时计算，未使用图片素材。','Snow','Computed in real time, without image files.'),
 ('“外观”页面的预览图','背景为 Hermann Dischler《结冰的冷杉》，摄影 Axel Killian，CC BY 4.0，经裁剪。','Previews of the looks','Background: Hermann Dischler, Frozen Firs on the Feldberg, photo Axel Killian, CC BY 4.0, cropped.'),
 ('“平安夜的真实星空”','恒星数据来自 d3-celestial，Olaf Frohn，BSD 3-Clause。','“The Real Sky on Christmas Eve”','Star data from d3-celestial by Olaf Frohn, BSD 3-Clause.'),
 ('装饰“标本图谱”','植物取自 Otto Wilhelm Thomé 的图谱（1885 年），鸟类由 J. G. Keulemans 绘制（1869 年和 1871–1881 年）。均为公有领域作品。','Decorations: Botanical plates','Plants by Otto Wilhelm Thomé (1885), birds by J. G. Keulemans (1869 and 1871–1881). All in the public domain.'),
 ('装饰“古画小人”','取自 Hendrick Avercamp《A Scene on the Ice》（约 1625 年），华盛顿国家美术馆，公有领域。冰鞋和毡帽由 OpenAI 图像模型补画。','Decorations: Old master','From Hendrick Avercamp, A Scene on the Ice (about 1625), National Gallery of Art, Washington, public domain. Skates and felt hat added with an OpenAI image model.'),
 ('其他装饰','由 OpenAI 图像模型绘制，经程序抠图和拼接。麦秆吊饰、绳子、灯光和动作均为实时计算。','Other decorations','Drawn with an OpenAI image model, then cut and fitted by a program. The himmeli, cords, light and movement are computed in real time.')]
S=[('pendant','蓝纸挂坠','Pendant'),('native','系统压印','Embossed'),('line','一笔画','One Line'),('sheets','彩色纸页','Coloured Sheets'),('costume','圣诞装扮','Dressed Up'),('animals','熟睡的动物','Sleeping Animals'),('crayon','蜡笔','Crayon'),('potato','土豆印','Potato Print'),('stitch','刺绣','Embroidery'),
 ('knit','毛衣','Knitted'),('ginger','糖霜姜饼','Iced Gingerbread'),('delft','青花瓷砖','Delft Tile'),('redcut','红色剪纸','Red Paper Cut'),('stamp','复古版画','Engraving'),('water','冬季植物','Winter Botanicals'),('marble','大理石纹纸','Marbled Paper'),('bit','黑白像素','One Bit'),('advent','降临节数字','Advent Numbers')]
if __name__=='__main__':
    root=pathlib.Path(__file__).resolve().parent.parent; miss=[a[4] for a in A if not (root/(a[4]+'.png')).exists()]; assert not miss,miss; assert len({a[1] for a in A})==len(A)
    out=root/'build/media'; out.mkdir(parents=True,exist_ok=True)
    kinds=[{'id':k[0],'zh':k[1],'en':k[2],'noteZh':k[3],'noteEn':k[4]} for k in (photo,art,draw,hand,quiet,code,more)]
    json.dump({'kinds':kinds,'wallpapers':[{'id':a[1],'kind':a[0][0],'zh':a[2],'en':a[3],'credit':a[5] if len(a)>5 else None,'link':a[6] if len(a)>6 else None} for a in A],'icons':[{'id':s[0],'zh':s[1],'en':s[2],'roles':sorted({f.stem.split('@')[0] for f in (root/'icons/build'/s[0]).glob('*.png')})} for s in S],'others':[{'zh':o[0],'noteZh':o[1],'en':o[2],'noteEn':o[3]} for o in O]},open(out/'list.json','w'),ensure_ascii=False,indent=1)
    json.dump({a[1]:a[4]+'.png' for a in A},open(root/'build/sources.json','w'),indent=1)          # where the full-size pictures lie: for scripts/pack.swift only, the app does not carry it
    print(len(A),'wallpapers',len(S),'icon sets')
