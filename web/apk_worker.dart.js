(function dartProgram(){function copyProperties(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
b[q]=a[q]}}function mixinPropertiesHard(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
if(!b.hasOwnProperty(q)){b[q]=a[q]}}}function mixinPropertiesEasy(a,b){Object.assign(b,a)}var z=function(){var s=function(){}
s.prototype={p:{}}
var r=new s()
if(!(Object.getPrototypeOf(r)&&Object.getPrototypeOf(r).p===s.prototype.p))return false
try{if(typeof navigator!="undefined"&&typeof navigator.userAgent=="string"&&navigator.userAgent.indexOf("Chrome/")>=0)return true
if(typeof version=="function"&&version.length==0){var q=version()
if(/^\d+\.\d+\.\d+\.\d+$/.test(q))return true}}catch(p){}return false}()
function inherit(a,b){a.prototype.constructor=a
a.prototype["$i"+a.name]=a
if(b!=null){if(z){Object.setPrototypeOf(a.prototype,b.prototype)
return}var s=Object.create(b.prototype)
copyProperties(a.prototype,s)
a.prototype=s}}function inheritMany(a,b){for(var s=0;s<b.length;s++){inherit(b[s],a)}}function mixinEasy(a,b){mixinPropertiesEasy(b.prototype,a.prototype)
a.prototype.constructor=a}function mixinHard(a,b){mixinPropertiesHard(b.prototype,a.prototype)
a.prototype.constructor=a}function lazy(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){a[b]=d()}a[c]=function(){return this[b]}
return a[b]}}function lazyFinal(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){var r=d()
if(a[b]!==s){A.vn(b)}a[b]=r}var q=a[b]
a[c]=function(){return q}
return q}}function makeConstList(a,b){if(b!=null)A.i(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var s=0;s<a.length;++s){convertToFastObject(a[s])}}var y=0
function instanceTearOffGetter(a,b){var s=null
return a?function(c){if(s===null)s=A.mv(b)
return new s(c,this)}:function(){if(s===null)s=A.mv(b)
return new s(this,null)}}function staticTearOffGetter(a){var s=null
return function(){if(s===null)s=A.mv(a).prototype
return s}}var x=0
function tearOffParameters(a,b,c,d,e,f,g,h,i,j){if(typeof h=="number"){h+=x}return{co:a,iS:b,iI:c,rC:d,dV:e,cs:f,fs:g,fT:h,aI:i||0,nDA:j}}function installStaticTearOff(a,b,c,d,e,f,g,h){var s=tearOffParameters(a,true,false,c,d,e,f,g,h,false)
var r=staticTearOffGetter(s)
a[b]=r}function installInstanceTearOff(a,b,c,d,e,f,g,h,i,j){c=!!c
var s=tearOffParameters(a,false,c,d,e,f,g,h,i,!!j)
var r=instanceTearOffGetter(c,s)
a[b]=r}function setOrUpdateInterceptorsByTag(a){var s=v.interceptorsByTag
if(!s){v.interceptorsByTag=a
return}copyProperties(a,s)}function setOrUpdateLeafTags(a){var s=v.leafTags
if(!s){v.leafTags=a
return}copyProperties(a,s)}function updateTypes(a){var s=v.types
var r=s.length
s.push.apply(s,a)
return r}function updateHolder(a,b){copyProperties(b,a)
return a}var hunkHelpers=function(){var s=function(a,b,c,d,e){return function(f,g,h,i){return installInstanceTearOff(f,g,a,b,c,d,[h],i,e,false)}},r=function(a,b,c,d){return function(e,f,g,h){return installStaticTearOff(e,f,a,b,c,[g],h,d)}}
return{inherit:inherit,inheritMany:inheritMany,mixin:mixinEasy,mixinHard:mixinHard,installStaticTearOff:installStaticTearOff,installInstanceTearOff:installInstanceTearOff,_instance_0u:s(0,0,null,["$0"],0),_instance_1u:s(0,1,null,["$1"],0),_instance_2u:s(0,2,null,["$2"],0),_instance_0i:s(1,0,null,["$0"],0),_instance_1i:s(1,1,null,["$1"],0),_instance_2i:s(1,2,null,["$2"],0),_static_0:r(0,null,["$0"],0),_static_1:r(1,null,["$1"],0),_static_2:r(2,null,["$2"],0),makeConstList:makeConstList,lazy:lazy,lazyFinal:lazyFinal,updateHolder:updateHolder,convertToFastObject:convertToFastObject,updateTypes:updateTypes,setOrUpdateInterceptorsByTag:setOrUpdateInterceptorsByTag,setOrUpdateLeafTags:setOrUpdateLeafTags}}()
function initializeDeferredHunk(a){x=v.types.length
a(hunkHelpers,v,w,$)}var J={
mC(a,b,c,d){return{i:a,p:b,e:c,x:d}},
lg(a){var s,r,q,p,o,n="_$dart_js",m=a[v.dispatchPropertyName]
if(m==null)if($.mA==null){A.v_()
m=a[v.dispatchPropertyName]}if(m!=null){s=m.p
if(!1===s)return m.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return m.i
if(m.e===r)throw A.b(A.nI("Return interceptor for "+A.G(s(a,m))))}q=a.constructor
if(q==null)p=null
else{o=$.k9
if(o==null)o=$.k9=A.lf(n)
p=q[o]}if(p!=null)return p
p=A.v7(a)
if(p!=null)return p
if(typeof a=="function")return B.d7
s=Object.getPrototypeOf(a)
if(s==null)return B.aB
if(s===Object.prototype)return B.aB
if(typeof q=="function"){o=$.k9
if(o==null)o=$.k9=A.lf(n)
Object.defineProperty(q,o,{value:B.Z,enumerable:false,writable:true,configurable:true})
return B.Z}return B.Z},
ii(a,b){if(a<0||a>4294967295)throw A.b(A.ad(a,0,4294967295,"length",null))
return J.qa(new Array(a),b)},
nn(a,b){if(a<0)throw A.b(A.K("Length must be a non-negative integer: "+a,null))
return A.i(new Array(a),b.h("H<0>"))},
cX(a,b){if(a<0)throw A.b(A.K("Length must be a non-negative integer: "+a,null))
return A.i(new Array(a),b.h("H<0>"))},
qa(a,b){var s=A.i(a,b.h("H<0>"))
s.$flags=1
return s},
qb(a,b){var s=t.e8
return J.pI(s.a(a),s.a(b))},
no(a){if(a<256)switch(a){case 9:case 10:case 11:case 12:case 13:case 32:case 133:case 160:return!0
default:return!1}switch(a){case 5760:case 8192:case 8193:case 8194:case 8195:case 8196:case 8197:case 8198:case 8199:case 8200:case 8201:case 8202:case 8232:case 8233:case 8239:case 8287:case 12288:case 65279:return!0
default:return!1}},
qd(a,b){var s,r
for(s=a.length;b<s;){r=a.charCodeAt(b)
if(r!==32&&r!==13&&!J.no(r))break;++b}return b},
qe(a,b){var s,r,q
for(s=a.length;b>0;b=r){r=b-1
if(!(r<s))return A.a(a,r)
q=a.charCodeAt(r)
if(q!==32&&q!==13&&!J.no(q))break}return b},
cQ(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.dS.prototype
return J.fs.prototype}if(typeof a=="string")return J.bB.prototype
if(a==null)return J.dT.prototype
if(typeof a=="boolean")return J.dR.prototype
if(Array.isArray(a))return J.H.prototype
if(typeof a!="object"){if(typeof a=="function")return J.bC.prototype
if(typeof a=="symbol")return J.cZ.prototype
if(typeof a=="bigint")return J.cY.prototype
return a}if(a instanceof A.F)return a
return J.lg(a)},
bh(a){if(typeof a=="string")return J.bB.prototype
if(a==null)return a
if(Array.isArray(a))return J.H.prototype
if(typeof a!="object"){if(typeof a=="function")return J.bC.prototype
if(typeof a=="symbol")return J.cZ.prototype
if(typeof a=="bigint")return J.cY.prototype
return a}if(a instanceof A.F)return a
return J.lg(a)},
b8(a){if(a==null)return a
if(Array.isArray(a))return J.H.prototype
if(typeof a!="object"){if(typeof a=="function")return J.bC.prototype
if(typeof a=="symbol")return J.cZ.prototype
if(typeof a=="bigint")return J.cY.prototype
return a}if(a instanceof A.F)return a
return J.lg(a)},
oM(a){if(typeof a=="number")return J.cq.prototype
if(a==null)return a
if(!(a instanceof A.F))return J.c7.prototype
return a},
oN(a){if(typeof a=="number")return J.cq.prototype
if(typeof a=="string")return J.bB.prototype
if(a==null)return a
if(!(a instanceof A.F))return J.c7.prototype
return a},
uV(a){if(typeof a=="string")return J.bB.prototype
if(a==null)return a
if(!(a instanceof A.F))return J.c7.prototype
return a},
hA(a){if(a==null)return a
if(typeof a!="object"){if(typeof a=="function")return J.bC.prototype
if(typeof a=="symbol")return J.cZ.prototype
if(typeof a=="bigint")return J.cY.prototype
return a}if(a instanceof A.F)return a
return J.lg(a)},
pD(a,b){if(typeof a=="number"&&typeof b=="number")return a+b
return J.oN(a).v(a,b)},
L(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.cQ(a).a4(a,b)},
pE(a,b){if(typeof a=="number"&&typeof b=="number")return a>=b
return J.oM(a).aG(a,b)},
b0(a,b){if(typeof b==="number")if(Array.isArray(a)||typeof a=="string"||A.v5(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.bh(a).t(a,b)},
dt(a,b,c){return J.b8(a).i(a,b,c)},
pF(a,b){return J.b8(a).k(a,b)},
pG(a,b){return J.uV(a).fh(a,b)},
pH(a,b){return J.b8(a).bI(a,b)},
eP(a){return J.hA(a).fi(a)},
du(a,b,c){return J.hA(a).cb(a,b,c)},
hF(a){return J.hA(a).fj(a)},
ck(a,b,c){return J.hA(a).cc(a,b,c)},
n4(a){return J.b8(a).bJ(a)},
pI(a,b){return J.oN(a).J(a,b)},
lD(a,b){return J.bh(a).G(a,b)},
hG(a,b){return J.b8(a).a2(a,b)},
pJ(a,b,c,d){return J.b8(a).bw(a,b,c,d)},
bi(a){return J.cQ(a).gL(a)},
n5(a){return J.bh(a).gT(a)},
pK(a){return J.bh(a).gaT(a)},
bx(a){return J.b8(a).gE(a)},
a6(a){return J.bh(a).gj(a)},
pL(a){return J.hA(a).gfB(a)},
n6(a){return J.cQ(a).gX(a)},
pM(a){return J.b8(a).gak(a)},
pN(a,b,c,d,e){return J.b8(a).F(a,b,c,d,e)},
hH(a,b){return J.b8(a).aJ(a,b)},
pO(a,b,c){return J.b8(a).aP(a,b,c)},
pP(a,b){return J.b8(a).dU(a,b)},
pQ(a){return J.b8(a).fN(a)},
pR(a,b){return J.oM(a).ah(a,b)},
bT(a){return J.cQ(a).l(a)},
fq:function fq(){},
dR:function dR(){},
dT:function dT(){},
dV:function dV(){},
c0:function c0(){},
fI:function fI(){},
c7:function c7(){},
bC:function bC(){},
cY:function cY(){},
cZ:function cZ(){},
H:function H(a){this.$ti=a},
fr:function fr(){},
ij:function ij(a){this.$ti=a},
cl:function cl(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
cq:function cq(){},
dS:function dS(){},
fs:function fs(){},
bB:function bB(){}},A={lO:function lO(){},
nh(a,b,c){if(t.O.b(a))return new A.en(a,b.h("@<0>").P(c).h("en<1,2>"))
return new A.cm(a,b.h("@<0>").P(c).h("cm<1,2>"))},
nr(a){return new A.c_("Field '"+a+"' has been assigned during initialization.")},
il(a){return new A.c_("Field '"+a+"' has not been initialized.")},
qf(a){return new A.c_("Field '"+a+"' has already been initialized.")},
oQ(a){var s,r=a^48
if(r<=9)return r
s=a|32
if(97<=s&&s<=102)return s-87
return-1},
bM(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
iE(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
eN(a,b,c){return a},
mB(a){var s,r
for(s=$.aZ.length,r=0;r<s;++r)if(a===$.aZ[r])return!0
return!1},
cx(a,b,c,d){A.aD(b,"start")
if(c!=null){A.aD(c,"end")
if(b>c)A.d(A.ad(b,0,c,"start",null))}return new A.cw(a,b,c,d.h("cw<0>"))},
qj(a,b,c,d){if(t.O.b(a))return new A.dK(a,b,c.h("@<0>").P(d).h("dK<1,2>"))
return new A.bH(a,b,c.h("@<0>").P(d).h("bH<1,2>"))},
nE(a,b,c){var s="count"
if(t.O.b(a)){A.i7(b,s,t.S)
A.aD(b,s)
return new A.cW(a,b,c.h("cW<0>"))}A.i7(b,s,t.S)
A.aD(b,s)
return new A.bK(a,b,c.h("bK<0>"))},
bZ(){return new A.bo("No element")},
lN(){return new A.bo("Too many elements")},
nm(){return new A.bo("Too few elements")},
cA:function cA(a){this.a=0
this.b=a},
cb:function cb(){},
dH:function dH(a,b){this.a=a
this.$ti=b},
cm:function cm(a,b){this.a=a
this.$ti=b},
en:function en(a,b){this.a=a
this.$ti=b},
el:function el(){},
by:function by(a,b){this.a=a
this.$ti=b},
c_:function c_(a){this.a=a},
fc:function fc(a){this.a=a},
iC:function iC(){},
o:function o(){},
ac:function ac(){},
cw:function cw(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.$ti=d},
bG:function bG(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
bH:function bH(a,b,c){this.a=a
this.b=b
this.$ti=c},
dK:function dK(a,b,c){this.a=a
this.b=b
this.$ti=c},
e_:function e_(a,b,c){var _=this
_.a=null
_.b=a
_.c=b
_.$ti=c},
aC:function aC(a,b,c){this.a=a
this.b=b
this.$ti=c},
ae:function ae(a,b,c){this.a=a
this.b=b
this.$ti=c},
cy:function cy(a,b,c){this.a=a
this.b=b
this.$ti=c},
dO:function dO(a,b,c){this.a=a
this.b=b
this.$ti=c},
dP:function dP(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
bK:function bK(a,b,c){this.a=a
this.b=b
this.$ti=c},
cW:function cW(a,b,c){this.a=a
this.b=b
this.$ti=c},
ee:function ee(a,b,c){this.a=a
this.b=b
this.$ti=c},
dL:function dL(a){this.$ti=a},
dM:function dM(a){this.$ti=a},
aA:function aA(){},
c8:function c8(){},
d4:function d4(){},
c5:function c5(a,b){this.a=a
this.$ti=b},
eE:function eE(){},
p0(a){var s=A.p_(a)
if(s!=null)return s
return"minified:"+a},
v5(a,b){var s
if(b!=null){s=b.x
if(s!=null)return s}return t.aU.b(a)},
G(a){var s
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
s=J.bT(a)
return s},
e8(a){var s,r=$.nw
if(r==null)r=$.nw=Symbol("identityHashCode")
s=a[r]
if(s==null){s=Math.random()*0x3fffffff|0
a[r]=s}return s},
lX(a,b){var s,r,q,p,o,n=null,m=/^\s*[+-]?((0x[a-f0-9]+)|(\d+)|([a-z0-9]+))\s*$/i.exec(a)
if(m==null)return n
if(3>=m.length)return A.a(m,3)
s=m[3]
if(b==null){if(s!=null)return parseInt(a,10)
if(m[2]!=null)return parseInt(a,16)
return n}if(b<2||b>36)throw A.b(A.ad(b,2,36,"radix",n))
if(b===10&&s!=null)return parseInt(a,10)
if(b<10||s==null){r=b<=10?47+b:86+b
q=m[1]
for(p=q.length,o=0;o<p;++o)if((q.charCodeAt(o)|32)>r)return n}return parseInt(a,b)},
fJ(a){var s,r,q,p
if(a instanceof A.F)return A.aL(A.aM(a),null)
s=J.cQ(a)
if(s===B.d5||s===B.d8||t.ak.b(a)){r=B.a6(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return A.aL(A.aM(a),null)},
nx(a){var s,r,q
if(a==null||typeof a=="number"||A.kK(a))return J.bT(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.bY)return a.l(0)
if(a instanceof A.b4)return a.fd(!0)
s=$.px()
for(r=0;r<1;++r){q=s[r].jP(a)
if(q!=null)return q}return"Instance of '"+A.fJ(a)+"'"},
qo(){return Date.now()},
qq(){var s,r
if($.iz!==0)return
$.iz=1000
if(typeof window=="undefined")return
s=window
if(s==null)return
if(!!s.dartUseDateNowForTicks)return
r=s.performance
if(r==null)return
if(typeof r.now!="function")return
$.iz=1e6
$.lY=new A.iy(r)},
nv(a){var s,r,q,p,o=a.length
if(o<=500)return String.fromCharCode.apply(null,a)
for(s="",r=0;r<o;r=q){q=r+500
p=q<o?q:o
s+=String.fromCharCode.apply(null,a.slice(r,p))}return s},
qr(a){var s,r,q,p=A.i([],t.t)
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.W)(a),++r){q=a[r]
if(!A.cM(q))throw A.b(A.cf(q))
if(q<=65535)B.b.k(p,q)
else if(q<=1114111){B.b.k(p,55296+(B.a.n(q-65536,10)&1023))
B.b.k(p,56320+(q&1023))}else throw A.b(A.cf(q))}return A.nv(p)},
ny(a){var s,r,q
for(s=a.length,r=0;r<s;++r){q=a[r]
if(!A.cM(q))throw A.b(A.cf(q))
if(q<0)throw A.b(A.cf(q))
if(q>65535)return A.qr(a)}return A.nv(a)},
qs(a,b,c){var s,r,q,p
if(c<=500&&b===0&&c===a.length)return String.fromCharCode.apply(null,a)
for(s=b,r="";s<c;s=q){q=s+500
p=q<c?q:c
r+=String.fromCharCode.apply(null,a.subarray(s,p))}return r},
Y(a){var s
if(0<=a){if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((B.a.n(s,10)|55296)>>>0,s&1023|56320)}}throw A.b(A.ad(a,0,1114111,null,null))},
qp(a){var s=a.$thrownJsError
if(s==null)return null
return A.ch(s)},
nz(a,b){var s
if(a.$thrownJsError==null){s=new Error()
A.ab(a,s)
a.$thrownJsError=s
s.stack=b.l(0)}},
b_(a){throw A.b(A.cf(a))},
a(a,b){if(a==null)J.a6(a)
throw A.b(A.lc(a,b))},
lc(a,b){var s,r="index"
if(!A.cM(b))return new A.aO(!0,b,r,null)
s=A.A(J.a6(a))
if(b<0||b>=s)return A.ig(b,s,a,r)
return A.nB(b,r)},
uO(a,b,c){if(a<0||a>c)return A.ad(a,0,c,"start",null)
if(b!=null)if(b<a||b>c)return A.ad(b,a,c,"end",null)
return new A.aO(!0,b,"end",null)},
cf(a){return new A.aO(!0,a,null,null)},
b(a){return A.ab(a,new Error())},
ab(a,b){var s
if(a==null)a=new A.bN()
b.dartException=a
s=A.vo
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
vo(){return J.bT(this.dartException)},
d(a,b){throw A.ab(a,b==null?new Error():b)},
c(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
A.d(A.rX(a,b,c),s)},
rX(a,b,c){var s,r,q,p,o,n,m,l,k
if(typeof b=="string")s=b
else{r="[]=;add;removeWhere;retainWhere;removeRange;setRange;setInt8;setInt16;setInt32;setUint8;setUint16;setUint32;setFloat32;setFloat64".split(";")
q=r.length
p=b
if(p>q){c=p/q|0
p%=q}s=r[p]}o=typeof c=="string"?c:"modify;remove from;add to".split(";")[c]
n=t.j.b(a)?"list":"ByteData"
m=a.$flags|0
l="a "
if((m&4)!==0)k="constant "
else if((m&2)!==0){k="unmodifiable "
l="an "}else k=(m&1)!==0?"fixed-length ":""
return new A.bq("'"+s+"': Cannot "+o+" "+l+k+n)},
W(a){throw A.b(A.az(a))},
bO(a){var s,r,q,p,o,n
a=A.oV(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=A.i([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new A.iF(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
iG(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
nH(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
lP(a,b){var s=b==null,r=s?null:b.method
return new A.ft(a,r,s?null:b.receiver)},
a3(a){var s
if(a==null)return new A.it(a)
if(a instanceof A.dN){s=a.a
return A.cj(a,s==null?A.di(s):s)}if(typeof a!=="object")return a
if("dartException" in a)return A.cj(a,a.dartException)
return A.uq(a)},
cj(a,b){if(t.C.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
uq(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((B.a.n(r,16)&8191)===10)switch(q){case 438:return A.cj(a,A.lP(A.G(s)+" (Error "+q+")",null))
case 445:case 5007:A.G(s)
return A.cj(a,new A.e6())}}if(a instanceof TypeError){p=$.p8()
o=$.p9()
n=$.pa()
m=$.pb()
l=$.pe()
k=$.pf()
j=$.pd()
$.pc()
i=$.ph()
h=$.pg()
g=p.aO(s)
if(g!=null)return A.cj(a,A.lP(A.r(s),g))
else{g=o.aO(s)
if(g!=null){g.method="call"
return A.cj(a,A.lP(A.r(s),g))}else if(n.aO(s)!=null||m.aO(s)!=null||l.aO(s)!=null||k.aO(s)!=null||j.aO(s)!=null||m.aO(s)!=null||i.aO(s)!=null||h.aO(s)!=null){A.r(s)
return A.cj(a,new A.e6())}}return A.cj(a,new A.fU(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new A.ef()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return A.cj(a,new A.aO(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new A.ef()
return a},
ch(a){var s
if(a instanceof A.dN)return a.b
if(a==null)return new A.ex(a)
s=a.$cachedTrace
if(s!=null)return s
s=new A.ex(a)
if(typeof a==="object")a.$cachedTrace=s
return s},
mD(a){if(a==null)return J.bi(a)
if(typeof a=="object")return A.e8(a)
return J.bi(a)},
uS(a,b){var s,r,q,p=a.length
for(s=0;s<p;s=q){r=s+1
q=r+1
b.i(0,a[s],a[r])}return b},
uT(a,b){var s,r=a.length
for(s=0;s<r;++s)b.k(0,a[s])
return b},
tg(a,b,c,d,e,f){t.Z.a(a)
switch(A.A(b)){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.b(A.lK("Unsupported number of arguments for wrapped closure"))},
dm(a,b){var s=a.$identity
if(!!s)return s
s=A.uI(a,b)
a.$identity=s
return s},
uI(a,b){var s
switch(b){case 0:s=a.$0
break
case 1:s=a.$1
break
case 2:s=a.$2
break
case 3:s=a.$3
break
case 4:s=a.$4
break
default:s=null}if(s!=null)return s.bind(a)
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.tg)},
q3(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new A.fQ().constructor.prototype):Object.create(new A.cV(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=A.ni(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=A.q_(a1,h,g)
s[a]=p
for(o=p,n=1;n<d.length;++n){m=d[n]
if(typeof m=="string"){l=i[m]
k=m
m=l}else k=""
j=c[n]
if(j!=null){if(q)m=A.ni(k,m,g,f)
s[j]=m}if(n===e)o=m}s.$C=o
s.$R=a2.rC
s.$D=a2.dV
return r},
q_(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.b("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.pX)}throw A.b("Error in functionType of tearoff")},
q0(a,b,c,d){var s=A.ng
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
ni(a,b,c,d){if(c)return A.q2(a,b,d)
return A.q0(b.length,d,a,b)},
q1(a,b,c,d){var s=A.ng,r=A.pY
switch(b?-1:a){case 0:throw A.b(new A.fN("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,r,s)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,r,s)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,r,s)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,r,s)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,r,s)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,r,s)
default:return function(e,f,g){return function(){var q=[g(this)]
Array.prototype.push.apply(q,arguments)
return e.apply(f(this),q)}}(d,r,s)}},
q2(a,b,c){var s,r
if($.ne==null)$.ne=A.nd("interceptor")
if($.nf==null)$.nf=A.nd("receiver")
s=b.length
r=A.q1(s,c,a,b)
return r},
mv(a){return A.q3(a)},
pX(a,b){return A.eD(v.typeUniverse,A.aM(a.a),b)},
ng(a){return a.a},
pY(a){return a.b},
nd(a){var s,r,q,p=new A.cV("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw A.b(A.K("Field name "+a+" not found.",null))},
lf(a){return v.getIsolateTag(a)},
wm(a,b,c){Object.defineProperty(a,b,{value:c,enumerable:false,writable:true,configurable:true})},
v7(a){var s,r,q,p,o,n=A.r($.oO.$1(a)),m=$.ld[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.lo[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=A.kx($.oI.$2(a,n))
if(q!=null){m=$.ld[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.lo[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=A.lq(s)
$.ld[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.lo[n]=s
return s}if(p==="-"){o=A.lq(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return A.oT(a,s)
if(p==="*")throw A.b(A.nI(n))
if(v.leafTags[n]===true){o=A.lq(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return A.oT(a,s)},
oT(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.mC(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
lq(a){return J.mC(a,!1,null,!!a.$iaQ)},
v9(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return A.lq(s)
else return J.mC(s,c,null,null)},
v_(){if(!0===$.mA)return
$.mA=!0
A.v0()},
v0(){var s,r,q,p,o,n,m,l
$.ld=Object.create(null)
$.lo=Object.create(null)
A.uZ()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.oU.$1(o)
if(n!=null){m=A.v9(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
uZ(){var s,r,q,p,o,n,m=B.aY()
m=A.dl(B.aZ,A.dl(B.b_,A.dl(B.a7,A.dl(B.a7,A.dl(B.b0,A.dl(B.b1,A.dl(B.b2(B.a6),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.oO=new A.lj(p)
$.oI=new A.lk(o)
$.oU=new A.ll(n)},
dl(a,b){return a(b)||b},
rl(a,b){var s,r
for(s=0;s<a.length;++s){r=a[s]
if(!(s<b.length))return A.a(b,s)
if(!J.L(r,b[s]))return!1}return!0},
uL(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
np(a,b,c,d,e,f){var s=b?"m":"",r=c?"":"i",q=d?"u":"",p=e?"s":"",o=function(g,h){try{return new RegExp(g,h)}catch(n){return n}}(a,s+r+q+p+f)
if(o instanceof RegExp)return o
throw A.b(A.C("Illegal RegExp pattern ("+String(o)+")",a,null))},
vi(a,b,c){var s=a.indexOf(b,c)
return s>=0},
mx(a){if(a.indexOf("$",0)>=0)return a.replace(/\$/g,"$$$$")
return a},
vl(a,b,c,d){var s=b.eB(a,d)
if(s==null)return a
return A.oY(a,s.b.index,s.gci(),c)},
oV(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
bw(a,b,c){var s
if(typeof b=="string")return A.vk(a,b,c)
if(b instanceof A.dU){s=b.geO()
s.lastIndex=0
return a.replace(s,A.mx(c))}return A.vj(a,b,c)},
vj(a,b,c){var s,r,q,p
for(s=J.pG(b,a),s=s.gE(s),r=0,q="";s.u();){p=s.gD()
q=q+a.substring(r,p.ge2())+c
r=p.gci()}s=q+a.substring(r)
return s.charCodeAt(0)==0?s:s},
vk(a,b,c){var s,r,q
if(b===""){if(a==="")return c
s=a.length
for(r=c,q=0;q<s;++q)r=r+a[q]+c
return r.charCodeAt(0)==0?r:r}if(a.indexOf(b,0)<0)return a
if(a.length<500||c.indexOf("$",0)>=0)return a.split(b).join(c)
return a.replace(new RegExp(A.oV(b),"g"),A.mx(c))},
vm(a,b,c,d){return d===0?a.replace(b.b,A.mx(c)):A.vl(a,b,c,d)},
oY(a,b,c,d){return a.substring(0,b)+d+a.substring(c)},
a2:function a2(a,b){this.a=a
this.b=b},
bQ:function bQ(a,b){this.a=a
this.b=b},
cK:function cK(a,b,c){this.a=a
this.b=b
this.c=c},
df:function df(a){this.a=a},
dI:function dI(){},
bz:function bz(a,b,c){this.a=a
this.b=b
this.$ti=c},
eo:function eo(a,b){this.a=a
this.$ti=b},
cE:function cE(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
dJ:function dJ(){},
cn:function cn(a,b,c){this.a=a
this.b=b
this.$ti=c},
iy:function iy(a){this.a=a},
ec:function ec(){},
iF:function iF(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
e6:function e6(){},
ft:function ft(a,b,c){this.a=a
this.b=b
this.c=c},
fU:function fU(a){this.a=a},
it:function it(a){this.a=a},
dN:function dN(a,b){this.a=a
this.b=b},
ex:function ex(a){this.a=a
this.b=null},
bY:function bY(){},
fa:function fa(){},
fb:function fb(){},
fS:function fS(){},
fQ:function fQ(){},
cV:function cV(a,b){this.a=a
this.b=b},
fN:function fN(a){this.a=a},
bD:function bD(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
ik:function ik(a){this.a=a},
im:function im(a,b){var _=this
_.a=a
_.b=b
_.d=_.c=null},
aR:function aR(a,b){this.a=a
this.$ti=b},
bE:function bE(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
dZ:function dZ(a,b){this.a=a
this.$ti=b},
bF:function bF(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
a8:function a8(a,b){this.a=a
this.$ti=b},
dY:function dY(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
lj:function lj(a){this.a=a},
lk:function lk(a){this.a=a},
ll:function ll(a){this.a=a},
b4:function b4(){},
cJ:function cJ(){},
dd:function dd(){},
de:function de(){},
dU:function dU(a,b){var _=this
_.a=a
_.b=b
_.e=_.d=_.c=null},
eq:function eq(a){this.b=a},
h_:function h_(a,b,c){this.a=a
this.b=b
this.c=c},
h0:function h0(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
fR:function fR(a,b){this.a=a
this.c=b},
hn:function hn(a,b,c){this.a=a
this.b=b
this.c=c},
ho:function ho(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
vn(a){throw A.ab(A.nr(a),new Error())},
e(){throw A.ab(A.il(""),new Error())},
dr(){throw A.ab(A.qf(""),new Error())},
oZ(){throw A.ab(A.nr(""),new Error())},
md(){var s=new A.h4("")
return s.b=s},
jH(a){var s=new A.h4(a)
return s.b=s},
h4:function h4(a){this.a=a
this.b=null},
kC(a,b,c){},
T(a){var s,r,q
if(t.aP.b(a))return a
s=J.bh(a)
r=A.d_(s.gj(a),null,!1,t.z)
for(q=0;q<s.gj(a);++q)B.b.i(r,q,s.t(a,q))
return r},
qk(a){return new DataView(new ArrayBuffer(a))},
ql(a,b,c){A.kC(a,b,c)
return c==null?new DataView(a,b):new DataView(a,b,c)},
lU(a){return new Int16Array(A.T(a))},
qm(a){return new Int8Array(a)},
qn(a){return new Uint16Array(a)},
e3(a){return new Uint16Array(A.T(a))},
iq(a){return new Uint32Array(A.T(a))},
ir(a){return new Uint8Array(a)},
bm(a){return new Uint8Array(A.T(a))},
lV(a,b,c){A.kC(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
bS(a,b,c){if(a>>>0!==a||a>=c)throw A.b(A.lc(b,a))},
mm(a,b,c){var s
if(!(a>>>0!==a))if(b==null)s=a>c
else s=b>>>0!==b||a>b||b>c
else s=!0
if(s)throw A.b(A.uO(a,b,c))
if(b==null)return c
return b},
c1:function c1(){},
d1:function d1(){},
e1:function e1(){},
km:function km(a){this.a=a},
e0:function e0(){},
ao:function ao(){},
c2:function c2(){},
aU:function aU(){},
fB:function fB(){},
fC:function fC(){},
fD:function fD(){},
fE:function fE(){},
fF:function fF(){},
e2:function e2(){},
e4:function e4(){},
e5:function e5(){},
aV:function aV(){},
er:function er(){},
es:function es(){},
et:function et(){},
eu:function eu(){},
lZ(a,b){var s=b.c
return s==null?b.c=A.eB(a,"a7",[b.x]):s},
nD(a){var s=a.w
if(s===6||s===7)return A.nD(a.x)
return s===11||s===12},
qw(a){return a.as},
va(a,b){var s,r=b.length
for(s=0;s<r;++s)if(!a[s].b(b[s]))return!1
return!0},
cg(a){return A.kl(v.typeUniverse,a,!1)},
cO(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=A.cO(a1,s,a3,a4)
if(r===s)return a2
return A.o9(a1,r,!0)
case 7:s=a2.x
r=A.cO(a1,s,a3,a4)
if(r===s)return a2
return A.o8(a1,r,!0)
case 8:q=a2.y
p=A.dk(a1,q,a3,a4)
if(p===q)return a2
return A.eB(a1,a2.x,p)
case 9:o=a2.x
n=A.cO(a1,o,a3,a4)
m=a2.y
l=A.dk(a1,m,a3,a4)
if(n===o&&l===m)return a2
return A.mi(a1,n,l)
case 10:k=a2.x
j=a2.y
i=A.dk(a1,j,a3,a4)
if(i===j)return a2
return A.oa(a1,k,i)
case 11:h=a2.x
g=A.cO(a1,h,a3,a4)
f=a2.y
e=A.uh(a1,f,a3,a4)
if(g===h&&e===f)return a2
return A.o7(a1,g,e)
case 12:d=a2.y
a4+=d.length
c=A.dk(a1,d,a3,a4)
o=a2.x
n=A.cO(a1,o,a3,a4)
if(c===d&&n===o)return a2
return A.mj(a1,n,c,!0)
case 13:b=a2.x
if(b<a4)return a2
a=a3[b-a4]
if(a==null)return a2
return a
default:throw A.b(A.f2("Attempted to substitute unexpected RTI kind "+a0))}},
dk(a,b,c,d){var s,r,q,p,o=b.length,n=A.kq(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=A.cO(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
ui(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=A.kq(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=A.cO(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
uh(a,b,c,d){var s,r=b.a,q=A.dk(a,r,c,d),p=b.b,o=A.dk(a,p,c,d),n=b.c,m=A.ui(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new A.h8()
s.a=q
s.b=o
s.c=m
return s},
i(a,b){a[v.arrayRti]=b
return a},
mw(a){var s=a.$S
if(s!=null){if(typeof s=="number")return A.uX(s)
return a.$S()}return null},
v3(a,b){var s
if(A.nD(b))if(a instanceof A.bY){s=A.mw(a)
if(s!=null)return s}return A.aM(a)},
aM(a){if(a instanceof A.F)return A.q(a)
if(Array.isArray(a))return A.M(a)
return A.mp(J.cQ(a))},
M(a){var s=a[v.arrayRti],r=t.gn
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
q(a){var s=a.$ti
return s!=null?s:A.mp(a)},
mp(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return A.tc(a,s)},
tc(a,b){var s=a instanceof A.bY?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=A.rv(v.typeUniverse,s.name)
b.$ccache=r
return r},
uX(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=A.kl(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
uW(a){return A.bu(A.q(a))},
mu(a){var s
if(a instanceof A.b4)return a.eE()
s=a instanceof A.bY?A.mw(a):null
if(s!=null)return s
if(t.dm.b(a))return J.n6(a).a
if(Array.isArray(a))return A.M(a)
return A.aM(a)},
bu(a){var s=a.r
return s==null?a.r=new A.kk(a):s},
uR(a,b){var s,r,q=b,p=q.length
if(p===0)return t.bQ
if(0>=p)return A.a(q,0)
s=A.eD(v.typeUniverse,A.mu(q[0]),"@<0>")
for(r=1;r<p;++r){if(!(r<q.length))return A.a(q,r)
s=A.oc(v.typeUniverse,s,A.mu(q[r]))}return A.eD(v.typeUniverse,s,a)},
b9(a){return A.bu(A.kl(v.typeUniverse,a,!1))},
tb(a){var s=this
s.b=A.ub(s)
return s.b(a)},
ub(a){var s,r,q,p,o
if(a===t.K)return A.tm
if(A.cR(a))return A.tq
s=a.w
if(s===6)return A.t6
if(s===1)return A.os
if(s===7)return A.th
r=A.ua(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(A.cR)){a.f="$i"+q
if(q==="n")return A.tk
if(a===t.m)return A.tj
return A.tp}}else if(s===10){p=A.uL(a.x,a.y)
o=p==null?A.os:p
return o==null?A.di(o):o}return A.t4},
ua(a){if(a.w===8){if(a===t.S)return A.cM
if(a===t.i||a===t.o)return A.tl
if(a===t.N)return A.to
if(a===t.y)return A.kK}return null},
ta(a){var s=this,r=A.t3
if(A.cR(s))r=A.rF
else if(s===t.K)r=A.di
else if(A.dn(s)){r=A.t5
if(s===t.h6)r=A.eF
else if(s===t.dk)r=A.kx
else if(s===t.b)r=A.rD
else if(s===t.cg)r=A.oj
else if(s===t.cD)r=A.rE
else if(s===t.an)r=A.dh}else if(s===t.S)r=A.A
else if(s===t.N)r=A.r
else if(s===t.y)r=A.kw
else if(s===t.o)r=A.oi
else if(s===t.i)r=A.oh
else if(s===t.m)r=A.p
s.a=r
return s.a(a)},
t4(a){var s=this
if(a==null)return A.dn(s)
return A.v6(v.typeUniverse,A.v3(a,s),s)},
t6(a){if(a==null)return!0
return this.x.b(a)},
tp(a){var s,r=this
if(a==null)return A.dn(r)
s=r.f
if(a instanceof A.F)return!!a[s]
return!!J.cQ(a)[s]},
tk(a){var s,r=this
if(a==null)return A.dn(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof A.F)return!!a[s]
return!!J.cQ(a)[s]},
tj(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.F)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
or(a){if(typeof a=="object"){if(a instanceof A.F)return t.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
t3(a){var s=this
if(a==null){if(A.dn(s))return a}else if(s.b(a))return a
throw A.ab(A.on(a,s),new Error())},
t5(a){var s=this
if(a==null||s.b(a))return a
throw A.ab(A.on(a,s),new Error())},
on(a,b){return new A.ez("TypeError: "+A.o0(a,A.aL(b,null)))},
o0(a,b){return A.fg(a)+": type '"+A.aL(A.mu(a),null)+"' is not a subtype of type '"+b+"'"},
b5(a,b){return new A.ez("TypeError: "+A.o0(a,b))},
th(a){var s=this
return s.x.b(a)||A.lZ(v.typeUniverse,s).b(a)},
tm(a){return a!=null},
di(a){if(a!=null)return a
throw A.ab(A.b5(a,"Object"),new Error())},
tq(a){return!0},
rF(a){return a},
os(a){return!1},
kK(a){return!0===a||!1===a},
kw(a){if(!0===a)return!0
if(!1===a)return!1
throw A.ab(A.b5(a,"bool"),new Error())},
rD(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.ab(A.b5(a,"bool?"),new Error())},
oh(a){if(typeof a=="number")return a
throw A.ab(A.b5(a,"double"),new Error())},
rE(a){if(typeof a=="number")return a
if(a==null)return a
throw A.ab(A.b5(a,"double?"),new Error())},
cM(a){return typeof a=="number"&&Math.floor(a)===a},
A(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.ab(A.b5(a,"int"),new Error())},
eF(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.ab(A.b5(a,"int?"),new Error())},
tl(a){return typeof a=="number"},
oi(a){if(typeof a=="number")return a
throw A.ab(A.b5(a,"num"),new Error())},
oj(a){if(typeof a=="number")return a
if(a==null)return a
throw A.ab(A.b5(a,"num?"),new Error())},
to(a){return typeof a=="string"},
r(a){if(typeof a=="string")return a
throw A.ab(A.b5(a,"String"),new Error())},
kx(a){if(typeof a=="string")return a
if(a==null)return a
throw A.ab(A.b5(a,"String?"),new Error())},
p(a){if(A.or(a))return a
throw A.ab(A.b5(a,"JSObject"),new Error())},
dh(a){if(a==null)return a
if(A.or(a))return a
throw A.ab(A.b5(a,"JSObject?"),new Error())},
oz(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+A.aL(a[q],b)
return s},
tQ(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+A.oz(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=A.aL(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
oo(a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=", ",a2=null
if(a5!=null){s=a5.length
if(a4==null)a4=A.i([],t.s)
else a2=a4.length
r=a4.length
for(q=s;q>0;--q)B.b.k(a4,"T"+(r+q))
for(p=t.X,o="<",n="",q=0;q<s;++q,n=a1){m=a4.length
l=m-1-q
if(!(l>=0))return A.a(a4,l)
o=o+n+a4[l]
k=a5[q]
j=k.w
if(!(j===2||j===3||j===4||j===5||k===p))o+=" extends "+A.aL(k,a4)}o+=">"}else o=""
p=a3.x
i=a3.y
h=i.a
g=h.length
f=i.b
e=f.length
d=i.c
c=d.length
b=A.aL(p,a4)
for(a="",a0="",q=0;q<g;++q,a0=a1)a+=a0+A.aL(h[q],a4)
if(e>0){a+=a0+"["
for(a0="",q=0;q<e;++q,a0=a1)a+=a0+A.aL(f[q],a4)
a+="]"}if(c>0){a+=a0+"{"
for(a0="",q=0;q<c;q+=3,a0=a1){a+=a0
if(d[q+1])a+="required "
a+=A.aL(d[q+2],a4)+" "+d[q]}a+="}"}if(a2!=null){a4.toString
a4.length=a2}return o+"("+a+") => "+b},
aL(a,b){var s,r,q,p,o,n,m,l=a.w
if(l===5)return"erased"
if(l===2)return"dynamic"
if(l===3)return"void"
if(l===1)return"Never"
if(l===4)return"any"
if(l===6){s=a.x
r=A.aL(s,b)
q=s.w
return(q===11||q===12?"("+r+")":r)+"?"}if(l===7)return"FutureOr<"+A.aL(a.x,b)+">"
if(l===8){p=A.up(a.x)
o=a.y
return o.length>0?p+("<"+A.oz(o,b)+">"):p}if(l===10)return A.tQ(a,b)
if(l===11)return A.oo(a,b,null)
if(l===12)return A.oo(a.x,b,a.y)
if(l===13){n=a.x
m=b.length
n=m-1-n
if(!(n>=0&&n<m))return A.a(b,n)
return b[n]}return"?"},
up(a){var s=A.p_(a)
if(s!=null)return s
return"minified:"+a},
rw(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
rv(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return A.kl(a,b,!1)
else if(typeof m=="number"){s=m
r=A.eC(a,5,"#")
q=A.kq(s)
for(p=0;p<s;++p)q[p]=r
o=A.eB(a,b,q)
n[b]=o
return o}else return m},
ru(a,b){return A.oe(a.tR,b)},
rt(a,b){return A.oe(a.eT,b)},
kl(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=A.ob(a,null,b,!1)
r.set(b,s)
return s},
eD(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=A.ob(a,b,c,!0)
q.set(c,r)
return r},
oc(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=A.mi(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
ob(a,b,c,d){return A.rj(A.rd(a,b,c,d))},
cd(a,b){b.a=A.ta
b.b=A.tb
return b},
eC(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new A.bd(null,null)
s.w=b
s.as=c
r=A.cd(a,s)
a.eC.set(c,r)
return r},
o9(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=A.rr(a,b,r,c)
a.eC.set(r,s)
return s},
rr(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!A.cR(b))if(!(b===t.P||b===t.T))if(s!==6)r=s===7&&A.dn(b.x)
if(r)return b
else if(s===1)return t.P}q=new A.bd(null,null)
q.w=6
q.x=b
q.as=c
return A.cd(a,q)},
o8(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=A.rp(a,b,r,c)
a.eC.set(r,s)
return s},
rp(a,b,c,d){var s,r
if(d){s=b.w
if(A.cR(b)||b===t.K)return b
else if(s===1)return A.eB(a,"a7",[b])
else if(b===t.P||b===t.T)return t.eH}r=new A.bd(null,null)
r.w=7
r.x=b
r.as=c
return A.cd(a,r)},
rs(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new A.bd(null,null)
s.w=13
s.x=b
s.as=q
r=A.cd(a,s)
a.eC.set(q,r)
return r},
eA(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
ro(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
eB(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+A.eA(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new A.bd(null,null)
r.w=8
r.x=b
r.y=c
if(c.length>0)r.c=c[0]
r.as=p
q=A.cd(a,r)
a.eC.set(p,q)
return q},
mi(a,b,c){var s,r,q,p,o,n
if(b.w===9){s=b.x
r=b.y.concat(c)}else{r=c
s=b}q=s.as+(";<"+A.eA(r)+">")
p=a.eC.get(q)
if(p!=null)return p
o=new A.bd(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=A.cd(a,o)
a.eC.set(q,n)
return n},
oa(a,b,c){var s,r,q="+"+(b+"("+A.eA(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new A.bd(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=A.cd(a,s)
a.eC.set(q,r)
return r},
o7(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+A.eA(m)
if(j>0){s=l>0?",":""
g+=s+"["+A.eA(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+A.ro(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new A.bd(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=A.cd(a,p)
a.eC.set(r,o)
return o},
mj(a,b,c,d){var s,r=b.as+("<"+A.eA(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=A.rq(a,b,c,r,d)
a.eC.set(r,s)
return s},
rq(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=A.kq(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=A.cO(a,b,r,0)
m=A.dk(a,c,r,0)
return A.mj(a,n,m,c!==m)}}l=new A.bd(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return A.cd(a,l)},
rd(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
rj(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=A.rf(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=A.o3(a,r,l,k,!1)
else if(q===46)r=A.o3(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(A.cH(a.u,a.e,k.pop()))
break
case 94:k.push(A.rs(a.u,k.pop()))
break
case 35:k.push(A.eC(a.u,5,"#"))
break
case 64:k.push(A.eC(a.u,2,"@"))
break
case 126:k.push(A.eC(a.u,3,"~"))
break
case 60:k.push(a.p)
a.p=k.length
break
case 62:A.rh(a,k)
break
case 38:A.rg(a,k)
break
case 63:p=a.u
k.push(A.o9(p,A.cH(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(A.o8(p,A.cH(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:A.re(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
A.o4(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
A.rk(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-2)
break
case 43:n=l.indexOf("(",r)
k.push(l.substring(r,n))
k.push(-4)
k.push(a.p)
a.p=k.length
r=n+1
break
default:throw"Bad character "+q}}}m=k.pop()
return A.cH(a.u,a.e,m)},
rf(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
o3(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=A.rw(s,o.x)[p]
if(n==null)A.d('No "'+p+'" in "'+A.qw(o)+'"')
d.push(A.eD(s,o,n))}else d.push(p)
return m},
rh(a,b){var s,r=a.u,q=A.o2(a,b),p=b.pop()
if(typeof p=="string")b.push(A.eB(r,p,q))
else{s=A.cH(r,a.e,p)
switch(s.w){case 11:b.push(A.mj(r,s,q,a.n))
break
default:b.push(A.mi(r,s,q))
break}}},
re(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=A.o2(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=A.cH(p,a.e,o)
q=new A.h8()
q.a=s
q.b=n
q.c=m
b.push(A.o7(p,r,q))
return
case-4:b.push(A.oa(p,b.pop(),s))
return
default:throw A.b(A.f2("Unexpected state under `()`: "+A.G(o)))}},
rg(a,b){var s=b.pop()
if(0===s){b.push(A.eC(a.u,1,"0&"))
return}if(1===s){b.push(A.eC(a.u,4,"1&"))
return}throw A.b(A.f2("Unexpected extended operation "+A.G(s)))},
o2(a,b){var s=b.splice(a.p)
A.o4(a.u,a.e,s)
a.p=b.pop()
return s},
cH(a,b,c){if(typeof c=="string")return A.eB(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.ri(a,b,c)}else return c},
o4(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=A.cH(a,b,c[s])},
rk(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=A.cH(a,b,c[s])},
ri(a,b,c){var s,r,q=b.w
if(q===9){if(c===0)return b.x
s=b.y
r=s.length
if(c<=r)return s[c-1]
c-=r
b=b.x
q=b.w}else if(c===0)return b
if(q!==8)throw A.b(A.f2("Indexed base must be an interface type"))
s=b.y
if(c<=s.length)return s[c-1]
throw A.b(A.f2("Bad index "+c+" for "+b.l(0)))},
v6(a,b,c){var s,r=b.d
if(r==null)r=b.d=new Map()
s=r.get(c)
if(s==null){s=A.aj(a,b,null,c,null)
r.set(c,s)}return s},
aj(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b===d)return!0
if(A.cR(d))return!0
s=b.w
if(s===4)return!0
if(A.cR(b))return!1
if(b.w===1)return!0
r=s===13
if(r)if(A.aj(a,c[b.x],c,d,e))return!0
q=d.w
p=t.P
if(b===p||b===t.T){if(q===7)return A.aj(a,b,c,d.x,e)
return d===p||d===t.T||q===6}if(d===t.K){if(s===7)return A.aj(a,b.x,c,d,e)
return s!==6}if(s===7){if(!A.aj(a,b.x,c,d,e))return!1
return A.aj(a,A.lZ(a,b),c,d,e)}if(s===6)return A.aj(a,p,c,d,e)&&A.aj(a,b.x,c,d,e)
if(q===7){if(A.aj(a,b,c,d.x,e))return!0
return A.aj(a,b,c,A.lZ(a,d),e)}if(q===6)return A.aj(a,b,c,p,e)||A.aj(a,b,c,d.x,e)
if(r)return!1
p=s!==11
if((!p||s===12)&&d===t.Z)return!0
o=s===10
if(o&&d===t.gT)return!0
if(q===12){if(b===t.cj)return!0
if(s!==12)return!1
n=b.y
m=d.y
l=n.length
if(l!==m.length)return!1
c=c==null?n:n.concat(c)
e=e==null?m:m.concat(e)
for(k=0;k<l;++k){j=n[k]
i=m[k]
if(!A.aj(a,j,c,i,e)||!A.aj(a,i,e,j,c))return!1}return A.oq(a,b.x,c,d.x,e)}if(q===11){if(b===t.cj)return!0
if(p)return!1
return A.oq(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return A.ti(a,b,c,d,e)}if(o&&q===10)return A.tn(a,b,c,d,e)
return!1},
oq(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(!A.aj(a3,a4.x,a5,a6.x,a7))return!1
s=a4.y
r=a6.y
q=s.a
p=r.a
o=q.length
n=p.length
if(o>n)return!1
m=n-o
l=s.b
k=r.b
j=l.length
i=k.length
if(o+j<n+i)return!1
for(h=0;h<o;++h){g=q[h]
if(!A.aj(a3,p[h],a7,g,a5))return!1}for(h=0;h<m;++h){g=l[h]
if(!A.aj(a3,p[o+h],a7,g,a5))return!1}for(h=0;h<i;++h){g=l[m+h]
if(!A.aj(a3,k[h],a7,g,a5))return!1}f=s.c
e=r.c
d=f.length
c=e.length
for(b=0,a=0;a<c;a+=3){a0=e[a]
for(;;){if(b>=d)return!1
a1=f[b]
b+=3
if(a0<a1)return!1
a2=f[b-2]
if(a1<a0){if(a2)return!1
continue}g=e[a+1]
if(a2&&!g)return!1
g=f[b-1]
if(!A.aj(a3,e[a+2],a7,g,a5))return!1
break}}while(b<d){if(f[b+1])return!1
b+=3}return!0},
ti(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=A.eD(a,b,r[o])
return A.og(a,p,null,c,d.y,e)}return A.og(a,b.y,null,c,d.y,e)},
og(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!A.aj(a,b[s],d,e[s],f))return!1
return!0},
tn(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!A.aj(a,r[s],c,q[s],e))return!1
return!0},
dn(a){var s=a.w,r=!0
if(!(a===t.P||a===t.T))if(!A.cR(a))if(s!==6)r=s===7&&A.dn(a.x)
return r},
cR(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.X},
oe(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
kq(a){return a>0?new Array(a):v.typeUniverse.sEA},
bd:function bd(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
h8:function h8(){this.c=this.b=this.a=null},
kk:function kk(a){this.a=a},
h7:function h7(){},
ez:function ez(a){this.a=a},
qT(){var s,r,q
if(self.scheduleImmediate!=null)return A.uE()
if(self.MutationObserver!=null&&self.document!=null){s={}
r=self.document.createElement("div")
q=self.document.createElement("span")
s.a=null
new self.MutationObserver(A.dm(new A.jv(s),1)).observe(r,{childList:true})
return new A.ju(s,r,q)}else if(self.setImmediate!=null)return A.uF()
return A.uG()},
qU(a){self.scheduleImmediate(A.dm(new A.jw(t.M.a(a)),0))},
qV(a){self.setImmediate(A.dm(new A.jx(t.M.a(a)),0))},
qW(a){A.nG(B.b8,t.M.a(a))},
nG(a,b){var s=B.a.q(a.a,1000)
return A.rm(s,b)},
rm(a,b){var s=new A.ki()
s.hi(a,b)
return s},
x(a){return new A.h1(new A.S($.Z,a.h("S<0>")),a.h("h1<0>"))},
w(a,b){a.$2(0,null)
b.b=!0
return b.a},
j(a,b){A.rG(a,b)},
v(a,b){b.cd(a)},
u(a,b){b.dB(A.a3(a),A.ch(a))},
rG(a,b){var s,r,q=new A.ky(b),p=new A.kz(b)
if(a instanceof A.S)a.fc(q,p,t.z)
else{s=t.z
if(a instanceof A.S)a.fM(q,p,s)
else{r=new A.S($.Z,t._)
r.a=8
r.c=a
r.fc(q,p,s)}}},
y(a){var s=function(b,c){return function(d,e){while(true){try{b(d,e)
break}catch(q){e=q
d=c}}}}(a,1),r=$.Z
return r.eZ(r,t.cl.a(new A.l5(s)),t.H,t.S,t.z)},
o6(a,b,c){return 0},
i9(a){var s
if(t.C.b(a)){s=a.gbi()
if(s!=null)return s}return B.K},
nl(a,b){var s
if(!b.b(null))throw A.b(A.ba(null,"computation","The type parameter is not nullable"))
s=new A.S($.Z,b.h("S<0>"))
A.qA(a,new A.id(null,s,b))
return s},
td(a,b){var s=$.Z
if(s===B.u)return null
s.hR(s,a,b)
return null},
te(a,b){if($.Z!==B.u)A.td(a,b)
if(b==null)if(t.C.b(a)){b=a.gbi()
if(b==null){A.nz(a,B.K)
b=B.K}}else b=B.K
else if(t.C.b(a))A.nz(a,b)
return new A.b2(a,b)},
h9(a,b){var s=new A.S($.Z,b.h("S<0>"))
b.a(a)
s.a=8
s.c=a
return s},
k_(a,b,c){var s,r,q,p,o,n={},m=n.a=a
for(s=t._;r=m.a,(r&4)!==0;m=a){a=s.a(m.c)
n.a=a}if(m===b){s=A.qx()
b.cO(new A.b2(new A.aO(!0,m,null,"Cannot complete a future with itself"),s))
return}q=b.a&1
s=m.a=r|q
if((s&24)===0){p=t.F.a(b.c)
b.a=b.a&1|4
b.c=m
m.eS(p)
return}if(!c)if(b.c==null)m=(s&16)===0||q!==0
else m=!1
else m=!0
if(m){p=b.bE()
b.c_(n.a)
A.cC(b,p)
return}b.a^=2
o=b.b
o.bF(o,new A.k0(n,b))},
cC(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e={},d=e.a=a
for(s=t.n,r=t.F;;){q={}
p=d.a
o=(p&16)===0
n=!o
if(b==null){if(n&&(p&1)===0){m=s.a(d.c)
d=d.b
d.d7(d,m.a,m.b)}return}q.a=b
l=b.a
for(d=b;l!=null;d=l,l=k){d.a=null
A.cC(e.a,d)
q.a=l
k=l.a}j=e.a.c
q.b=n
q.c=j
if(o){p=d.c
p=(p&1)!==0||(p&15)===8}else p=!0
if(p){i=d.b.b
h=$.Z
if(h!==i)$.Z=i
else h=null
d=d.c
if((d&15)===8)new A.k4(q,e,n).$0()
else if(o){if((d&1)!==0)new A.k3(q,j).$0()}else if((d&2)!==0)new A.k2(e,q).$0()
if(h!=null)$.Z=h
d=q.c
if(d instanceof A.S){p=q.a.$ti
p=p.h("a7<2>").b(d)||!p.y[1].b(d)}else p=!1
if(p){g=q.a.b
if((d.a&24)!==0){f=r.a(g.c)
g.c=null
b=g.c5(f)
g.a=d.a&30|g.a&1
g.c=d.c
e.a=d
continue}else A.k_(d,g,!0)
return}}g=q.a.b
f=r.a(g.c)
g.c=null
b=g.c5(f)
d=q.b
p=q.c
if(!d){g.$ti.c.a(p)
g.a=8
g.c=p}else{s.a(p)
g.a=g.a&1|16
g.c=p}e.a=g
d=g}},
tS(a,b){var s=t.V
if(s.b(a))return b.eZ(b,s.a(a),t.z,t.K,t.l)
s=t.w
if(s.b(a))return b.f0(b,s.a(a),t.z,t.K)
throw A.b(A.ba(a,"onError",u.c))},
tC(){var s,r
for(s=$.dj;s!=null;s=$.dj){$.eJ=null
r=s.b
$.dj=r
if(r==null)$.eI=null
s.a.$0()}},
ud(){$.mq=!0
try{A.tC()}finally{$.eJ=null
$.mq=!1
if($.dj!=null)$.mO().$1(A.oJ())}},
oA(a){var s=new A.h2(a),r=$.eI
if(r==null){$.dj=$.eI=s
if(!$.mq)$.mO().$1(A.oJ())}else $.eI=r.b=s},
u7(a){var s,r,q,p=$.dj
if(p==null){A.oA(a)
$.eJ=$.eI
return}s=new A.h2(a)
r=$.eJ
if(r==null){s.b=p
$.dj=$.eJ=s}else{q=r.b
s.b=q
$.eJ=r.b=s
if(q==null)$.eI=s}},
vF(a,b){A.eN(a,"stream",t.K)
return new A.hm(b.h("hm<0>"))},
qA(a,b){var s=$.Z
if(s===B.u)return s.eo(s,a,t.M.a(b))
return s.eo(s,a,t.M.a(s.iX(b)))},
u2(a,b){A.u7(new A.kU(a,b))},
u3(a,b){if(B.u!==a)b=a.fl(b,t.H)
A.oA(b)},
jv:function jv(a){this.a=a},
ju:function ju(a,b,c){this.a=a
this.b=b
this.c=c},
jw:function jw(a){this.a=a},
jx:function jx(a){this.a=a},
ki:function ki(){},
kj:function kj(a,b){this.a=a
this.b=b},
h1:function h1(a,b){this.a=a
this.b=!1
this.$ti=b},
ky:function ky(a){this.a=a},
kz:function kz(a){this.a=a},
l5:function l5(a){this.a=a},
cL:function cL(a,b){var _=this
_.a=a
_.e=_.d=_.c=_.b=null
_.$ti=b},
cc:function cc(a,b){this.a=a
this.$ti=b},
b2:function b2(a,b){this.a=a
this.b=b},
id:function id(a,b,c){this.a=a
this.b=b
this.c=c},
h5:function h5(){},
cz:function cz(a,b){this.a=a
this.$ti=b},
cB:function cB(a,b,c,d,e){var _=this
_.a=null
_.b=a
_.c=b
_.d=c
_.e=d
_.$ti=e},
S:function S(a,b){var _=this
_.a=0
_.b=a
_.c=null
_.$ti=b},
jX:function jX(a,b){this.a=a
this.b=b},
k1:function k1(a,b){this.a=a
this.b=b},
k0:function k0(a,b){this.a=a
this.b=b},
jZ:function jZ(a,b){this.a=a
this.b=b},
jY:function jY(a,b){this.a=a
this.b=b},
k4:function k4(a,b,c){this.a=a
this.b=b
this.c=c},
k5:function k5(a,b){this.a=a
this.b=b},
k6:function k6(a){this.a=a},
k3:function k3(a,b){this.a=a
this.b=b},
k2:function k2(a,b){this.a=a
this.b=b},
h2:function h2(a){this.a=a
this.b=null},
hm:function hm(a){this.$ti=a},
iN:function iN(){},
iP:function iP(a,b,c){this.a=a
this.b=b
this.c=c},
iO:function iO(a,b){this.a=a
this.b=b},
kU:function kU(a,b){this.a=a
this.b=b},
qg(a,b){return new A.bD(a.h("@<0>").P(b).h("bD<1,2>"))},
cs(a,b,c){return b.h("@<0>").P(c).h("ns<1,2>").a(A.uS(a,new A.bD(b.h("@<0>").P(c).h("bD<1,2>"))))},
am(a,b){return new A.bD(a.h("@<0>").P(b).h("bD<1,2>"))},
qh(a){return new A.bg(a.h("bg<0>"))},
aS(a){return new A.bg(a.h("bg<0>"))},
ct(a,b){return b.h("lQ<0>").a(A.uT(a,new A.bg(b.h("bg<0>"))))},
mg(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
rc(a,b,c){var s=new A.cF(a,b,c.h("cF<0>"))
s.c=a.e
return s},
nt(a,b,c){var s=A.qg(b,c)
s.b6(0,a)
return s},
lT(a){var s,r
if(A.mB(a))return"{...}"
s=new A.bp("")
try{r={}
B.b.k($.aZ,a)
s.a+="{"
r.a=!0
a.bc(0,new A.ip(r,s))
s.a+="}"}finally{if(0>=$.aZ.length)return A.a($.aZ,-1)
$.aZ.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
bg:function bg(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
ep:function ep(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
he:function he(a){this.a=a
this.b=null},
cF:function cF(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
z:function z(){},
a9:function a9(){},
io:function io(a){this.a=a},
ip:function ip(a,b){this.a=a
this.b=b},
bJ:function bJ(){},
ew:function ew(){},
tH(a,b){var s,r,q,p=null
try{p=JSON.parse(a)}catch(r){s=A.a3(r)
q=A.C(String(s),null,null)
throw A.b(q)}q=A.kD(p)
return q},
kD(a){var s
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.hc(a,Object.create(null))
for(s=0;s<a.length;++s)a[s]=A.kD(a[s])
return a},
ry(a,b,c){var s,r,q,p,o,n=c-b
if(n<=4096)s=$.pu()
else s=new Uint8Array(n)
for(r=a.length,q=0;q<n;++q){p=b+q
if(!(p<r))return A.a(a,p)
o=a[p]
if((o&255)!==o)o=255
s[q]=o}return s},
rx(a,b,c,d){var s=a?$.pt():$.ps()
if(s==null)return null
if(0===c&&d===b.length)return A.od(s,b)
return A.od(s,b.subarray(c,d))},
od(a,b){var s,r
try{s=a.decode(b)
return s}catch(r){}return null},
nb(a,b,c,d,e,f){if(B.a.A(f,4)!==0)throw A.b(A.C("Invalid base64 padding, padded length must be multiple of four, is "+f,a,c))
if(d+e!==f)throw A.b(A.C("Invalid base64 padding, '=' not at the end",a,b))
if(e>2)throw A.b(A.C("Invalid base64 padding, more than two '=' characters",a,b))},
r_(a,b,c,d,e,f,g,a0){var s,r,q,p,o,n,m,l,k,j,i=a0>>>2,h=3-(a0&3)
for(s=b.length,r=a.length,q=f.$flags|0,p=c,o=0;p<d;++p){if(!(p<s))return A.a(b,p)
n=b[p]
o|=n
i=(i<<8|n)&16777215;--h
if(h===0){m=g+1
l=i>>>18&63
if(!(l<r))return A.a(a,l)
q&2&&A.c(f)
k=f.length
if(!(g<k))return A.a(f,g)
f[g]=a.charCodeAt(l)
g=m+1
l=i>>>12&63
if(!(l<r))return A.a(a,l)
if(!(m<k))return A.a(f,m)
f[m]=a.charCodeAt(l)
m=g+1
l=i>>>6&63
if(!(l<r))return A.a(a,l)
if(!(g<k))return A.a(f,g)
f[g]=a.charCodeAt(l)
g=m+1
l=i&63
if(!(l<r))return A.a(a,l)
if(!(m<k))return A.a(f,m)
f[m]=a.charCodeAt(l)
i=0
h=3}}if(o>=0&&o<=255){if(h<3){m=g+1
j=m+1
if(3-h===1){s=i>>>2&63
if(!(s<r))return A.a(a,s)
q&2&&A.c(f)
q=f.length
if(!(g<q))return A.a(f,g)
f[g]=a.charCodeAt(s)
s=i<<4&63
if(!(s<r))return A.a(a,s)
if(!(m<q))return A.a(f,m)
f[m]=a.charCodeAt(s)
g=j+1
if(!(j<q))return A.a(f,j)
f[j]=61
if(!(g<q))return A.a(f,g)
f[g]=61}else{s=i>>>10&63
if(!(s<r))return A.a(a,s)
q&2&&A.c(f)
q=f.length
if(!(g<q))return A.a(f,g)
f[g]=a.charCodeAt(s)
s=i>>>4&63
if(!(s<r))return A.a(a,s)
if(!(m<q))return A.a(f,m)
f[m]=a.charCodeAt(s)
g=j+1
s=i<<2&63
if(!(s<r))return A.a(a,s)
if(!(j<q))return A.a(f,j)
f[j]=a.charCodeAt(s)
if(!(g<q))return A.a(f,g)
f[g]=61}return 0}return(i<<2|3-h)>>>0}for(p=c;p<d;){if(!(p<s))return A.a(b,p)
n=b[p]
if(n>255)break;++p}if(!(p<s))return A.a(b,p)
throw A.b(A.ba(b,"Not a byte value at index "+p+": 0x"+B.a.ah(b[p],16),null))},
qZ(a,b,c,d,a0,a1){var s,r,q,p,o,n,m,l,k,j,i="Invalid encoding before padding",h="Invalid character",g=B.a.n(a1,2),f=a1&3,e=$.mP()
for(s=a.length,r=e.length,q=d.$flags|0,p=b,o=0;p<c;++p){if(!(p<s))return A.a(a,p)
n=a.charCodeAt(p)
o|=n
m=n&127
if(!(m<r))return A.a(e,m)
l=e[m]
if(l>=0){g=(g<<6|l)&16777215
f=f+1&3
if(f===0){k=a0+1
q&2&&A.c(d)
m=d.length
if(!(a0<m))return A.a(d,a0)
d[a0]=g>>>16&255
a0=k+1
if(!(k<m))return A.a(d,k)
d[k]=g>>>8&255
k=a0+1
if(!(a0<m))return A.a(d,a0)
d[a0]=g&255
a0=k
g=0}continue}else if(l===-1&&f>1){if(o>127)break
if(f===3){if((g&3)!==0)throw A.b(A.C(i,a,p))
k=a0+1
q&2&&A.c(d)
s=d.length
if(!(a0<s))return A.a(d,a0)
d[a0]=g>>>10
if(!(k<s))return A.a(d,k)
d[k]=g>>>2}else{if((g&15)!==0)throw A.b(A.C(i,a,p))
q&2&&A.c(d)
if(!(a0<d.length))return A.a(d,a0)
d[a0]=g>>>4}j=(3-f)*3
if(n===37)j+=2
return A.nS(a,p+1,c,-j-1)}throw A.b(A.C(h,a,p))}if(o>=0&&o<=127)return(g<<2|f)>>>0
for(p=b;p<c;++p){if(!(p<s))return A.a(a,p)
if(a.charCodeAt(p)>127)break}throw A.b(A.C(h,a,p))},
qX(a,b,c,d){var s=A.qY(a,b,c),r=(d&3)+(s-b),q=B.a.n(r,2)*3,p=r&3
if(p!==0&&s<c)q+=p-1
if(q>0)return new Uint8Array(q)
return $.pi()},
qY(a,b,c){var s,r=a.length,q=c,p=q,o=0
for(;;){if(!(p>b&&o<2))break
A:{--p
if(!(p>=0&&p<r))return A.a(a,p)
s=a.charCodeAt(p)
if(s===61){++o
q=p
break A}if((s|32)===100){if(p===b)break;--p
if(!(p>=0&&p<r))return A.a(a,p)
s=a.charCodeAt(p)}if(s===51){if(p===b)break;--p
if(!(p>=0&&p<r))return A.a(a,p)
s=a.charCodeAt(p)}if(s===37){++o
q=p
break A}break}}return q},
nS(a,b,c,d){var s,r,q
if(b===c)return d
s=-d-1
for(r=a.length;s>0;){if(!(b<r))return A.a(a,b)
q=a.charCodeAt(b)
if(s===3){if(q===61){s-=3;++b
break}if(q===37){--s;++b
if(b===c)break
if(!(b<r))return A.a(a,b)
q=a.charCodeAt(b)}else break}if((s>3?s-3:s)===2){if(q!==51)break;++b;--s
if(b===c)break
if(!(b<r))return A.a(a,b)
q=a.charCodeAt(b)}if((q|32)!==100)break;++b;--s
if(b===c)break}if(b!==c)throw A.b(A.C("Invalid padding character",a,b))
return-s-1},
nq(a,b,c){return new A.dW(a,b)},
rV(a){return a.aF()},
ra(a,b){return new A.kc(a,[],A.uJ())},
rb(a,b,c){var s,r=new A.bp(""),q=A.ra(r,b)
q.cF(a)
s=r.a
return s.charCodeAt(0)==0?s:s},
rz(a){switch(a){case 65:return"Missing extension byte"
case 67:return"Unexpected extension byte"
case 69:return"Invalid UTF-8 byte"
case 71:return"Overlong encoding"
case 73:return"Out of unicode range"
case 75:return"Encoded surrogate"
case 77:return"Unfinished UTF-8 octet sequence"
default:return""}},
hc:function hc(a,b){this.a=a
this.b=b
this.c=null},
hd:function hd(a){this.a=a},
ko:function ko(){},
kn:function kn(){},
f_:function f_(){},
hr:function hr(){},
f0:function f0(a){this.a=a},
hq:function hq(){},
dD:function dD(a,b){this.a=a
this.b=b},
cU:function cU(a){this.a=a},
dE:function dE(a){this.a=a},
jz:function jz(a){this.a=0
this.b=a},
f4:function f4(){},
jy:function jy(){this.a=0},
f9:function f9(){},
da:function da(a){this.a=a},
ay:function ay(){},
Q:function Q(){},
fe:function fe(){},
dW:function dW(a,b){this.a=a
this.b=b},
fv:function fv(a,b){this.a=a
this.b=b},
fu:function fu(){},
fx:function fx(a){this.b=a},
fw:function fw(a){this.a=a},
kd:function kd(){},
ke:function ke(a,b){this.a=a
this.b=b},
kc:function kc(a,b,c){this.c=a
this.a=b
this.b=c},
fy:function fy(){},
fz:function fz(a,b){this.a=a
this.b=b},
fV:function fV(){},
fX:function fX(){},
kp:function kp(a){this.b=0
this.c=a},
fW:function fW(a){this.a=a},
hs:function hs(a){this.a=a
this.b=16
this.c=0},
nZ(a,b){var s=A.r6(a,b)
if(s==null)throw A.b(A.C("Could not parse BigInt",a,null))
return s},
r3(a,b){var s,r,q=$.af(),p=a.length,o=4-p%4
if(o===4)o=0
for(s=0,r=0;r<p;++r){s=s*10+a.charCodeAt(r)-48;++o
if(o===4){q=q.U(0,$.mQ()).v(0,A.c9(s))
s=0
o=0}}if(b)return q.ai(0)
return q},
m9(a){if(48<=a&&a<=57)return a-48
return(a|32)-97+10},
r4(a,b,c){var s,r,q,p,o,n,m,l=a.length,k=l-b,j=B.w.j_(k/4),i=new Uint16Array(j),h=j-1,g=k-h*4
for(s=b,r=0,q=0;q<g;++q,s=p){p=s+1
if(!(s<l))return A.a(a,s)
o=A.m9(a.charCodeAt(s))
if(o>=16)return null
r=r*16+o}n=h-1
if(!(h>=0&&h<j))return A.a(i,h)
i[h]=r
for(;s<l;n=m){for(r=0,q=0;q<4;++q,s=p){p=s+1
if(!(s>=0&&s<l))return A.a(a,s)
o=A.m9(a.charCodeAt(s))
if(o>=16)return null
r=r*16+o}m=n-1
if(!(n>=0&&n<j))return A.a(i,n)
i[n]=r}if(j===1){if(0>=j)return A.a(i,0)
l=i[0]===0}else l=!1
if(l)return $.af()
l=A.aa(j,i)
return new A.U(l===0?!1:c,i,l)},
r5(a,b,c){var s,r,q,p=$.af(),o=A.c9(b)
for(s=a.length,r=0;r<s;++r){q=A.m9(a.charCodeAt(r))
if(q>=b)return null
p=p.U(0,o).v(0,A.c9(q))}if(c)return p.ai(0)
return p},
r6(a,b){var s,r,q,p,o,n,m,l=null
if(a==="")return l
s=$.pk().cq(a)
if(s==null)return l
r=s.b
q=r.length
if(1>=q)return A.a(r,1)
p=r[1]==="-"
if(4>=q)return A.a(r,4)
o=r[4]
n=r[3]
if(5>=q)return A.a(r,5)
m=r[5]
if(b<2||b>36)throw A.b(A.ad(b,2,36,"radix",l))
if(b===10&&o!=null)return A.r3(o,p)
if(b===16)r=o!=null||m!=null
else r=!1
if(r){if(o==null){m.toString
r=m}else r=o
return A.r4(r,0,p)}r=o==null?m:o
if(r==null){n.toString
r=n}return A.r5(r,b,p)},
aa(a,b){var s,r=b.length
for(;;){if(a>0){s=a-1
if(!(s<r))return A.a(b,s)
s=b[s]===0}else s=!1
if(!s)break;--a}return a},
d9(a,b,c,d){var s,r,q,p=new Uint16Array(d),o=c-b
for(s=a.length,r=0;r<o;++r){q=b+r
if(!(q>=0&&q<s))return A.a(a,q)
q=a[q]
if(!(r<d))return A.a(p,r)
p[r]=q}return p},
d8(a){var s
if(a===0)return $.af()
if(a===1)return $.al()
if(a===2)return $.mS()
if(Math.abs(a)<4294967296)return A.c9(B.a.cD(a))
s=A.r0(a)
return s},
c9(a){var s,r,q,p,o=a<0
if(o){if(a===-9223372036854776e3){s=new Uint16Array(4)
s[3]=32768
r=A.aa(4,s)
return new A.U(r!==0,s,r)}a=-a}if(a<65536){s=new Uint16Array(1)
s[0]=a
r=A.aa(1,s)
return new A.U(r===0?!1:o,s,r)}if(a<=4294967295){s=new Uint16Array(2)
s[0]=a&65535
s[1]=B.a.n(a,16)
r=A.aa(2,s)
return new A.U(r===0?!1:o,s,r)}r=B.a.q(B.a.gC(a)-1,16)+1
s=new Uint16Array(r)
for(q=0;a!==0;q=p){p=q+1
if(!(q<r))return A.a(s,q)
s[q]=a&65535
a=B.a.q(a,65536)}r=A.aa(r,s)
return new A.U(r===0?!1:o,s,r)},
r0(a){var s,r,q,p,o,n,m,l
if(isNaN(a)||a==1/0||a==-1/0)throw A.b(A.K("Value must be finite: "+a,null))
s=a<0
if(s)a=-a
a=Math.floor(a)
if(a===0)return $.af()
r=$.pj()
for(q=r.$flags|0,p=0;p<8;++p){q&2&&A.c(r)
if(!(p<8))return A.a(r,p)
r[p]=0}q=J.eP(B.d.gR(r))
q.$flags&2&&A.c(q,13)
q.setFloat64(0,a,!0)
o=(r[7]<<4>>>0)+(r[6]>>>4)-1075
n=new Uint16Array(4)
n[0]=(r[1]<<8>>>0)+r[0]
n[1]=(r[3]<<8>>>0)+r[2]
n[2]=(r[5]<<8>>>0)+r[4]
n[3]=r[6]&15|16
m=new A.U(!1,n,4)
if(o<0)l=m.ar(0,-o)
else l=o>0?m.m(0,o):m
if(s)return l.ai(0)
return l},
ma(a,b,c,d){var s,r,q,p,o
if(b===0)return 0
if(c===0&&d===a)return b
for(s=b-1,r=a.length,q=d.$flags|0;s>=0;--s){p=s+c
if(!(s<r))return A.a(a,s)
o=a[s]
q&2&&A.c(d)
if(!(p>=0&&p<d.length))return A.a(d,p)
d[p]=o}for(s=c-1;s>=0;--s){q&2&&A.c(d)
if(!(s<d.length))return A.a(d,s)
d[s]=0}return b+c},
nY(a,b,c,d){var s,r,q,p,o,n,m,l=B.a.q(c,16),k=B.a.A(c,16),j=16-k,i=B.a.m(1,j)-1
for(s=b-1,r=a.length,q=d.$flags|0,p=0;s>=0;--s){if(!(s<r))return A.a(a,s)
o=a[s]
n=s+l+1
m=B.a.b3(o,j)
q&2&&A.c(d)
if(!(n>=0&&n<d.length))return A.a(d,n)
d[n]=(m|p)>>>0
p=B.a.m(o&i,k)}q&2&&A.c(d)
if(!(l>=0&&l<d.length))return A.a(d,l)
d[l]=p},
mb(a,b,c,d){var s,r,q,p=B.a.q(c,16)
if(B.a.A(c,16)===0)return A.ma(a,b,p,d)
s=b+p+1
A.nY(a,b,c,d)
for(r=d.$flags|0,q=p;--q,q>=0;){r&2&&A.c(d)
if(!(q<d.length))return A.a(d,q)
d[q]=0}r=s-1
if(!(r>=0&&r<d.length))return A.a(d,r)
if(d[r]===0)s=r
return s},
ca(a,b,c,d){var s,r,q,p,o,n,m=B.a.q(c,16),l=B.a.A(c,16),k=16-l,j=B.a.m(1,l)-1,i=a.length
if(!(m>=0&&m<i))return A.a(a,m)
s=B.a.b3(a[m],l)
r=b-m-1
for(q=d.$flags|0,p=0;p<r;++p){o=p+m+1
if(!(o<i))return A.a(a,o)
n=a[o]
o=B.a.m((n&j)>>>0,k)
q&2&&A.c(d)
if(!(p<d.length))return A.a(d,p)
d[p]=(o|s)>>>0
s=B.a.b3(n,l)}q&2&&A.c(d)
if(!(r>=0&&r<d.length))return A.a(d,r)
d[r]=s},
aq(a,b,c,d){var s,r,q,p,o=b-d
if(o===0)for(s=b-1,r=a.length,q=c.length;s>=0;--s){if(!(s<r))return A.a(a,s)
p=a[s]
if(!(s<q))return A.a(c,s)
o=p-c[s]
if(o!==0)return o}return o},
bs(a,b,c,d,e){var s,r,q,p,o,n
for(s=a.length,r=c.length,q=e.$flags|0,p=0,o=0;o<d;++o){if(!(o<s))return A.a(a,o)
n=a[o]
if(!(o<r))return A.a(c,o)
p+=n+c[o]
q&2&&A.c(e)
if(!(o<e.length))return A.a(e,o)
e[o]=p&65535
p=p>>>16}for(o=d;o<b;++o){if(!(o>=0&&o<s))return A.a(a,o)
p+=a[o]
q&2&&A.c(e)
if(!(o<e.length))return A.a(e,o)
e[o]=p&65535
p=p>>>16}q&2&&A.c(e)
if(!(b>=0&&b<e.length))return A.a(e,b)
e[b]=p},
V(a,b,c,d,e){var s,r,q,p,o,n
for(s=a.length,r=c.length,q=e.$flags|0,p=0,o=0;o<d;++o){if(!(o<s))return A.a(a,o)
n=a[o]
if(!(o<r))return A.a(c,o)
p+=n-c[o]
q&2&&A.c(e)
if(!(o<e.length))return A.a(e,o)
e[o]=p&65535
p=0-(B.a.n(p,16)&1)}for(o=d;o<b;++o){if(!(o>=0&&o<s))return A.a(a,o)
p+=a[o]
q&2&&A.c(e)
if(!(o<e.length))return A.a(e,o)
e[o]=p&65535
p=0-(B.a.n(p,16)&1)}},
mc(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k
if(a===0)return
for(s=b.length,r=d.length,q=d.$flags|0,p=0;--f,f>=0;e=l,c=o){o=c+1
if(!(c<s))return A.a(b,c)
n=b[c]
if(!(e>=0&&e<r))return A.a(d,e)
m=a*n+d[e]+p
l=e+1
q&2&&A.c(d)
d[e]=m&65535
p=B.a.q(m,65536)}for(;p!==0;e=l){if(!(e>=0&&e<r))return A.a(d,e)
k=d[e]+p
l=e+1
q&2&&A.c(d)
d[e]=k&65535
p=B.a.q(k,65536)}},
r2(a,b,c,d,e){var s,r,q=b+d
for(s=e.$flags|0,r=q;--r,r>=0;){s&2&&A.c(e)
if(!(r<e.length))return A.a(e,r)
e[r]=0}for(s=c.length,r=0;r<d;){if(!(r<s))return A.a(c,r)
A.mc(c[r],a,0,e,r,b);++r}return q},
r1(a,b,c){var s,r,q,p=b.length
if(!(c>=0&&c<p))return A.a(b,c)
s=b[c]
if(s===a)return 65535
r=c-1
if(!(r>=0&&r<p))return A.a(b,r)
q=B.a.V((s<<16|b[r])>>>0,a)
if(q>65535)return 65535
return q},
nT(b5,b6,b7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7="Not coprime",a8="must not be zero",a9=b5.c,b0=b6.c,b1=a9>b0?a9:b0,b2=A.d9(b5.b,0,a9,b1),b3=A.d9(b6.b,0,b0,b1),b4=0
if(b7){if(b0===1){if(0>=b3.length)return A.a(b3,0)
s=b3[0]===1}else s=!1
if(s)return $.al()
if(b0!==0){if(0>=b3.length)return A.a(b3,0)
if((b3[0]&1)===0){if(0>=b2.length)return A.a(b2,0)
s=(b2[0]&1)===0}else s=!1}else s=!0
if(s)throw A.b(A.lK(a7))
r=b1}else{if(a9===0)throw A.b(A.ba(0,"this",a8))
if(b0===0)throw A.b(A.ba(0,"other",a8))
if(a9===1){if(0>=b2.length)return A.a(b2,0)
s=b2[0]===1}else s=!1
if(!s)if(b0===1){if(0>=b3.length)return A.a(b3,0)
s=b3[0]===1}else s=!1
else s=!0
if(s)return $.al()
if(0>=b2.length)return A.a(b2,0)
s=b3.length
for(;;){if((b2[0]&1)===0){if(0>=s)return A.a(b3,0)
q=(b3[0]&1)===0}else q=!1
if(!q)break
A.ca(b2,a9,1,b2)
A.ca(b3,b0,1,b3);++b4}if(b4>=16){p=B.a.q(b4,16)
a9-=p
b0-=p
r=b1-p}else r=b1
if(0>=s)return A.a(b3,0)
if((b3[0]&1)===1){o=b0
b0=a9
a9=o
o=b3
b3=b2
b2=o}}n=A.d9(b2,0,a9,b1)
m=A.d9(b3,0,b0,b1+2)
if(0>=b2.length)return A.a(b2,0)
l=(b2[0]&1)===0
k=r+1
j=k+2
i=$.pw()
if(l){i=new Uint16Array(j)
if(0>=j)return A.a(i,0)
i[0]=1
h=new Uint16Array(j)}else h=i
g=new Uint16Array(j)
f=new Uint16Array(j)
if(0>=j)return A.a(f,0)
f[0]=1
for(s=n.length,q=m.length,e=h.length,d=i.length,c=!1,b=!1,a=!1,a0=!1;;){if(0>=s)return A.a(n,0)
while((n[0]&1)===0){A.ca(n,r,1,n)
if(l){if(0>=d)return A.a(i,0)
if((i[0]&1)!==1){if(0>=j)return A.a(g,0)
a1=(g[0]&1)===1}else a1=!0
if(a1){if(c){if(!(r>=0&&r<d))return A.a(i,r)
c=i[r]!==0||A.aq(i,r,b3,r)>0
if(c)A.V(i,k,b3,r,i)
else A.V(b3,r,i,r,i)}else A.bs(i,k,b3,r,i)
if(a)A.bs(g,k,b2,r,g)
else{if(!(r>=0&&r<j))return A.a(g,r)
a1=g[r]!==0||A.aq(g,r,b2,r)>0
if(a1)A.V(g,k,b2,r,g)
else A.V(b2,r,g,r,g)
a=!a1}}A.ca(i,k,1,i)}else{if(0>=j)return A.a(g,0)
if((g[0]&1)===1)if(a)A.bs(g,k,b2,r,g)
else{if(!(r>=0&&r<j))return A.a(g,r)
a1=g[r]!==0||A.aq(g,r,b2,r)>0
if(a1)A.V(g,k,b2,r,g)
else A.V(b2,r,g,r,g)
a=!a1}}A.ca(g,k,1,g)}if(0>=q)return A.a(m,0)
while((m[0]&1)===0){A.ca(m,r,1,m)
if(l){if(0>=e)return A.a(h,0)
if((h[0]&1)===1||(f[0]&1)===1){if(b){if(!(r>=0&&r<e))return A.a(h,r)
b=h[r]!==0||A.aq(h,r,b3,r)>0
if(b)A.V(h,k,b3,r,h)
else A.V(b3,r,h,r,h)}else A.bs(h,k,b3,r,h)
if(a0)A.bs(f,k,b2,r,f)
else{if(!(r>=0&&r<j))return A.a(f,r)
a1=f[r]!==0||A.aq(f,r,b2,r)>0
if(a1)A.V(f,k,b2,r,f)
else A.V(b2,r,f,r,f)
a0=!a1}}A.ca(h,k,1,h)}else if((f[0]&1)===1)if(a0)A.bs(f,k,b2,r,f)
else{if(!(r>=0&&r<j))return A.a(f,r)
a1=f[r]!==0||A.aq(f,r,b2,r)>0
if(a1)A.V(f,k,b2,r,f)
else A.V(b2,r,f,r,f)
a0=!a1}A.ca(f,k,1,f)}if(A.aq(n,r,m,r)>=0){A.V(n,r,m,r,n)
if(l)if(c===b){a2=A.aq(i,k,h,k)
if(a2>0)A.V(i,k,h,k,i)
else{A.V(h,k,i,k,i)
c=!c&&a2!==0}}else A.bs(i,k,h,k,i)
if(a===a0){a3=A.aq(g,k,f,k)
if(a3>0)A.V(g,k,f,k,g)
else{A.V(f,k,g,k,g)
a=!a&&a3!==0}}else A.bs(g,k,f,k,g)}else{A.V(m,r,n,r,m)
if(l)if(b===c){a4=A.aq(h,k,i,k)
if(a4>0)A.V(h,k,i,k,h)
else{A.V(i,k,h,k,h)
b=!b&&a4!==0}}else A.bs(h,k,i,k,h)
if(a0===a){a5=A.aq(f,k,g,k)
if(a5>0)A.V(f,k,g,k,f)
else{A.V(g,k,f,k,f)
a0=!a0&&a5!==0}}else A.bs(f,k,g,k,f)}a6=r
for(;;){if(a6>0){a1=a6-1
if(!(a1<s))return A.a(n,a1)
a1=n[a1]===0}else a1=!1
if(!a1)break;--a6}if(a6===0)break}if(!b7){s=A.aa(b4>0?A.mb(m,r,b4,m):r,m)
return new A.U(!1,m,s)}a6=r-1
for(;;){if(a6>0){if(!(a6<q))return A.a(m,a6)
s=m[a6]===0}else s=!1
if(!s)break;--a6}if(a6===0){if(0>=q)return A.a(m,0)
s=m[0]!==1}else s=!0
if(s)throw A.b(A.lK(a7))
if(a0){if(!(r>=0&&r<j))return A.a(f,r)
for(;;){if(!(f[r]!==0||A.aq(f,r,b2,r)>0))break
A.V(f,k,b2,r,f)}A.V(b2,r,f,r,f)}else{if(!(r>=0&&r<j))return A.a(f,r)
for(;;){if(!(f[r]!==0||A.aq(f,r,b2,r)>=0))break
A.V(f,k,b2,r,f)}}s=A.aa(r,f)
return new A.U(!1,f,s)},
hB(a,b,c){var s
A.r(a)
A.eF(c)
t.ck.a(b)
s=A.lX(a,c)
if(s!=null)return s
if(b!=null)return b.$1(a)
throw A.b(A.C(a,null,null))},
q5(a,b){a=A.ab(a,new Error())
if(a==null)a=A.di(a)
a.stack=b.l(0)
throw a},
d_(a,b,c,d){var s,r=c?J.nn(a,d):J.ii(a,d)
if(a!==0&&b!=null)for(s=0;s<r.length;++s)r[s]=b
return r},
lR(a,b,c){var s,r=A.i([],c.h("H<0>"))
for(s=J.bx(a);s.u();)B.b.k(r,c.a(s.gD()))
if(b)return r
r.$flags=1
return r},
aT(a,b){var s,r
if(Array.isArray(a))return A.i(a.slice(0),b.h("H<0>"))
s=A.i([],b.h("H<0>"))
for(r=J.bx(a);r.u();)B.b.k(s,r.gD())
return s},
qi(a,b,c,d){var s,r=J.ii(a,d)
for(s=0;s<a;++s)B.b.i(r,s,b.$1(s))
return r},
lS(a,b){var s=A.lR(a,!1,b)
s.$flags=3
return s},
bL(a,b,c){var s,r,q,p,o
A.aD(b,"start")
s=c==null
r=!s
if(r){q=c-b
if(q<0)throw A.b(A.ad(c,b,null,"end",null))
if(q===0)return""}if(Array.isArray(a)){p=a
o=p.length
if(s)c=o
return A.ny(b>0||c<o?p.slice(b,c):p)}if(t.bm.b(a))return A.qz(a,b,c)
if(r)a=J.pP(a,c)
if(b>0)a=J.hH(a,b)
s=A.aT(a,t.S)
return A.ny(s)},
qz(a,b,c){var s=a.length
if(b>=s)return""
return A.qs(a,b,c==null||c>s?s:c)},
aJ(a,b){return new A.dU(a,A.np(a,!1,b,!1,!1,""))},
nF(a,b,c){var s=J.bx(b)
if(!s.u())return a
if(c.length===0){do a+=A.G(s.gD())
while(s.u())}else{a+=A.G(s.gD())
while(s.u())a=a+c+A.G(s.gD())}return a},
qx(){return A.ch(new Error())},
fg(a){if(typeof a=="number"||A.kK(a)||a==null)return J.bT(a)
if(typeof a=="string")return JSON.stringify(a)
return A.nx(a)},
nk(a,b){A.eN(a,"error",t.K)
A.eN(b,"stackTrace",t.l)
A.q5(a,b)},
f2(a){return new A.f1(a)},
K(a,b){return new A.aO(!1,null,b,a)},
ba(a,b,c){return new A.aO(!0,a,b,c)},
i7(a,b,c){return a},
nB(a,b){return new A.bI(null,null,!0,a,b,"Value not in range")},
ad(a,b,c,d,e){return new A.bI(b,c,!0,a,d,"Invalid value")},
qu(a,b,c,d){if(a<b||a>c)throw A.b(A.ad(a,b,c,d,null))
return a},
aE(a,b,c){if(0>a||a>c)throw A.b(A.ad(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.b(A.ad(b,a,c,"end",null))
return b}return c},
aD(a,b){if(a<0)throw A.b(A.ad(a,0,null,b,null))
return a},
ig(a,b,c,d){return new A.fk(b,!0,a,d,"Index out of range")},
br(a){return new A.bq(a)},
nI(a){return new A.fT(a)},
O(a){return new A.bo(a)},
az(a){return new A.fd(a)},
lK(a){return new A.jU(a)},
C(a,b,c){return new A.h(a,b,c)},
q9(a,b,c){var s,r
if(A.mB(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=A.i([],t.s)
B.b.k($.aZ,a)
try{A.tr(a,s)}finally{if(0>=$.aZ.length)return A.a($.aZ,-1)
$.aZ.pop()}r=A.nF(b,t.hf.a(s),", ")+c
return r.charCodeAt(0)==0?r:r},
ih(a,b,c){var s,r
if(A.mB(a))return b+"..."+c
s=new A.bp(b)
B.b.k($.aZ,a)
try{r=s
r.a=A.nF(r.a,a,", ")}finally{if(0>=$.aZ.length)return A.a($.aZ,-1)
$.aZ.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
tr(a,b){var s,r,q,p,o,n,m,l=a.gE(a),k=0,j=0
for(;;){if(!(k<80||j<3))break
if(!l.u())return
s=A.G(l.gD())
B.b.k(b,s)
k+=s.length+2;++j}if(!l.u()){if(j<=5)return
if(0>=b.length)return A.a(b,-1)
r=b.pop()
if(0>=b.length)return A.a(b,-1)
q=b.pop()}else{p=l.gD();++j
if(!l.u()){if(j<=4){B.b.k(b,A.G(p))
return}r=A.G(p)
if(0>=b.length)return A.a(b,-1)
q=b.pop()
k+=r.length+2}else{o=l.gD();++j
for(;l.u();p=o,o=n){n=l.gD();++j
if(j>100){for(;;){if(!(k>75&&j>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2;--j}B.b.k(b,"...")
return}}q=A.G(p)
r=A.G(o)
k+=r.length+q.length+4}}if(j>b.length+2){k+=5
m="..."}else m=null
for(;;){if(!(k>80&&b.length>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2
if(m==null){k+=5
m="..."}}if(m!=null)B.b.k(b,m)
B.b.k(b,q)
B.b.k(b,r)},
iu(a,b,c,d){var s
if(B.t===c){s=B.a.gL(a)
b=J.bi(b)
return A.iE(A.bM(A.bM($.hD(),s),b))}if(B.t===d){s=B.a.gL(a)
b=J.bi(b)
c=J.bi(c)
return A.iE(A.bM(A.bM(A.bM($.hD(),s),b),c))}s=B.a.gL(a)
b=J.bi(b)
c=J.bi(c)
d=J.bi(d)
d=A.iE(A.bM(A.bM(A.bM(A.bM($.hD(),s),b),c),d))
return d},
nu(a){var s,r,q=$.hD()
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.W)(a),++r)q=A.bM(q,J.bi(a[r]))
return A.iE(q)},
rQ(a,b){return 65536+((a&1023)<<10)+(b&1023)},
U:function U(a,b,c){this.a=a
this.b=b
this.c=c},
jB:function jB(){},
jC:function jC(){},
jA:function jA(a,b){this.a=a
this.b=b},
bA:function bA(a){this.a=a},
jT:function jT(){},
R:function R(){},
f1:function f1(a){this.a=a},
bN:function bN(){},
aO:function aO(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
bI:function bI(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
fk:function fk(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
bq:function bq(a){this.a=a},
fT:function fT(a){this.a=a},
bo:function bo(a){this.a=a},
fd:function fd(a){this.a=a},
fG:function fG(){},
ef:function ef(){},
jU:function jU(a){this.a=a},
h:function h(a,b,c){this.a=a
this.b=b
this.c=c},
fp:function fp(){},
l:function l(){},
aB:function aB(a,b,c){this.a=a
this.b=b
this.$ti=c},
au:function au(){},
F:function F(){},
hp:function hp(){},
iD:function iD(){this.b=this.a=0},
fM:function fM(a){var _=this
_.a=a
_.c=_.b=0
_.d=-1},
bp:function bp(a){this.a=a},
is:function is(a){this.a=a},
rO(a,b,c){t.Z.a(a)
if(A.A(c)>=1)return a.$1(b)
return a.$0()},
J(a,b){var s=new A.S($.Z,b.h("S<0>")),r=new A.cz(s,b.h("cz<0>"))
a.then(A.dm(new A.ls(r,b),1),A.dm(new A.lt(r),1))
return s},
ls:function ls(a,b){this.a=a
this.b=b},
lt:function lt(a){this.a=a},
hb:function hb(a){this.a=a},
pZ(a,b,c){return J.du(a,b,c)},
k(a,b,c){var s=a.BYTES_PER_ELEMENT
c=A.aE(b,c,B.a.V(a.byteLength,s))
return J.du(B.d.gR(a),a.byteOffset+b*s,(c-b)*s)},
E(a,b,c){var s=a.BYTES_PER_ELEMENT
c=A.aE(b,c,B.a.V(a.byteLength,s))
return J.ck(B.d.gR(a),a.byteOffset+b*s,(c-b)*s)},
ff:function ff(){},
lL(a,b){var s=new A.ie()
s.hb(a,b)
return s},
ie:function ie(){this.a=$
this.b=0
this.c=2147483647},
iK:function iK(){},
kr:function kr(){},
ks:function ks(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
iM:function iM(){},
kt:function kt(){},
q4(a,b,c,d,e){var s=A.mf(),r=A.mf(),q=A.mf(),p=new Uint16Array(16),o=new Uint32Array(573),n=new Uint8Array(573)
s=new A.ic(a,d,s,r,q,p,o,n)
s.i6(c,b,e)
s.hI(B.I)
return s},
nj(a,b,c,d){var s,r=b*2,q=a.length
if(!(r>=0&&r<q))return A.a(a,r)
r=a[r]
s=c*2
if(!(s>=0&&s<q))return A.a(a,s)
s=a[s]
if(r>=s)if(r===s){if(!(b>=0&&b<573))return A.a(d,b)
r=d[b]
if(!(c>=0&&c<573))return A.a(d,c)
r=r<=d[c]}else r=!1
else r=!0
return r},
mf(){return new A.k7()},
r8(a,b,c){var s,r,q,p,o,n,m,l=new Uint16Array(16)
for(s=0,r=1;r<=15;++r){s=s+c[r-1]<<1>>>0
if(!(r<16))return A.a(l,r)
l[r]=s}for(q=a.length,p=0;p<=b;++p){o=p*2
n=o+1
if(!(n<q))return A.a(a,n)
m=a[n]
if(m===0)continue
if(!(m<16))return A.a(l,m)
n=l[m]
if(!(m<16))return A.a(l,m)
l[m]=n+1
n=A.r9(n,m)
a.$flags&2&&A.c(a)
if(!(o<q))return A.a(a,o)
a[o]=n}},
r9(a,b){var s,r=0
do{s=A.aK(a,1)
r=(r|a&1)<<1>>>0
if(--b,b>0){a=s
continue}else break}while(!0)
return A.aK(r,1)},
o1(a){var s,r
if(a<256){s=$.mT()
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]}else{s=$.mT()
r=256+A.aK(a,7)
if(!(r<s.length))return A.a(s,r)
r=s[r]
s=r}return s},
mh(a,b,c,d,e){return new A.kh(a,b,c,d,e)},
aK(a,b){if(a>=0)return B.a.ar(a,b)
else return B.a.ar(a,b)+B.a.B(2,(~b>>>0)+65536&65535)},
db:function db(a,b){this.a=a
this.b=b},
ic:function ic(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=null
_.e=_.d=0
_.x=_.w=_.r=_.f=$
_.y=2
_.id=_.go=_.fy=_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=_.ch=_.ay=_.ax=_.at=_.as=_.Q=$
_.k1=0
_.p3=_.p2=_.p1=_.ok=_.k4=_.k3=_.k2=$
_.p4=c
_.R8=d
_.RG=e
_.rx=f
_.ry=g
_.x1=_.to=$
_.x2=h
_.ao=_.an=_.bL=_.co=_.bu=_.aN=_.cn=_.y2=_.y1=_.xr=$},
b3:function b3(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
k7:function k7(){this.c=this.b=this.a=$},
kh:function kh(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
fl:function fl(a,b,c){var _=this
_.a=a
_.b=null
_.c=b
_.d=null
_.e=c
_.f=!1
_.w=_.r=0},
iJ:function iJ(){},
iL:function iL(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
eg:function eg(a){var _=this
_.c=_.b=_.a=0
_.d=a
_.f=_.e=0
_.r=!1
_.w=32},
qS(a,b,c,d,e){var s,r,q,p,o,n,m,l,k
for(s=a.length,r=a.$flags|0,q=b,p=c,o=d;o>0;){n=e-p
n=n<o?n:o
for(m=0;m<n;++m){l=q+m
k=p+m
if(!(k>=0&&k<s))return A.a(a,k)
k=a[k]
r&2&&A.c(a)
if(!(l>=0&&l<s))return A.a(a,l)
a[l]=k}q+=n
p+=n
o-=n
if(p===e)p=0}return q},
nR(a,b,c,d){var s,r,q
a.$flags&2&&A.c(a,11)
s=d
r=c
q=b
do{a.setUint32(q,a.getUint32(r,!0),!0)
a.setUint32(q+4,a.getUint32(r+4,!0),!0)
q+=8
r+=8
s-=8}while(s>0)},
fZ:function fZ(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.x=a
_.y=b
_.z=c
_.Q=d
_.ay=_.ax=_.at=_.as=0
_.ch=e
_.a=f
_.b=g
_.c=h
_.d=i
_.e=j
_.f=k
_.w=_.r=$},
eh:function eh(a,b){var _=this
_.a=a
_.d=_.c=_.b=0
_.e=b},
ej(a){return new A.iS(a,null,null)},
rH(){return A.d(A.ej("Block header is truncated"))},
tL(){return A.d(A.ej("Raw block is truncated"))},
tZ(){return A.d(A.ej("RLE block byte is missing"))},
rR(){return A.d(A.ej("Compressed block is truncated"))},
tY(){return A.d(A.ej("Reserved block type"))},
rJ(a){return A.d(A.ej("Block of "+a+" bytes exceeds the block limit"))},
iS:function iS(a,b,c){this.a=a
this.b=b
this.c=c},
iQ:function iQ(a,b){this.a=a
this.b=b
this.c=!1},
qD(d0,d1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5=d1.b,c6=A.qO(d1.x,c5),c7=A.nJ(),c8=A.nJ(),c9=new Uint32Array(256)
c9=new A.jg(c7,c8,c9,new Uint32Array(1024))
s=new Uint32Array(198)
r=new Uint32Array(3)
q=new Uint32Array(3)
p=new Uint32Array(3)
if(c6==null)o=null
else{o=B.a.V(d0,c6.a)+1
n=new Uint32Array(o)
m=new Uint32Array(o)
o=new A.jd(n,m,new Uint32Array(o))}n=A.nO(d1)?B.a.B(1,d1.c):8
n=new Uint8Array(n)
m=$.mM()===B.i?0:7
l=new Uint32Array(4096)
k=new Uint32Array(4096)
j=new Uint32Array(3)
i=new Uint32Array(3)
h=new Int32Array(4099)
g=new Uint32Array(4099)
f=new Uint32Array(4099)
e=new Uint32Array(4099)
d=new Uint32Array(12297)
c=new Uint32Array(256)
b=new Uint32Array(36)
a=new Uint32Array(53)
a0=new Uint32Array(32)
a1=new Uint32Array(256)
a2=new Uint32Array(36)
a3=new Uint32Array(53)
a4=new Uint32Array(32)
a5=J.hF(B.d.gR(n))
a6=d1.a
a7=a6<2||a6>=4||A.jk(d1)?B.a.B(1,d1.c):1
a7=new Uint32Array(a7)
a8=a6===1||a6>=4||A.jk(d1)?B.a.m(1,d1.d):1
a8=new Uint32Array(a8)
a9=a6>=4
b0=a9?B.a.m(1,d1.d-1)-1:0
if(a9)a9=2
else a9=A.jk(d1)?1:0
b1=c5<17
b2=b1?c5:17
b3=d1.w
b4=b3===3
if(b4){b5=B.a.B(1,b1?c5:17)
b1=b5}else b1=1
b1=new Uint32Array(b1)
b5=b4?3:4
b6=A.qQ(d1)
b7=d1.c
if(b3<4)b3=4
b8=A.d7(d1)
b9=B.a.B(1,A.d7(d1))
c0=B.a.B(1,A.d7(d1))
c1=B.a.B(1,B.a.B(1,A.d7(d1)))
c2=B.a.m(1,A.d7(d1)-3)
c3=A.d7(d1)
c4=A.nO(d1)?B.a.B(1,b7):1
n=new A.ji(d1,a7,a8,b6,64-b7,b3,b8,b9,c0-1,c1-1,c2,56-b7+c3,b0,a9,b5,b2,b1,new Uint32Array(c4),n,a5,m,l,k,j,i,h,g,f,e,d,new A.jm(c,b,a,a0,a1,a2,a3,a4),new A.jl())
m=b4?3:4
l=new Uint8Array(d0+32)
m=m===3?3:4
A.k(l,0,null)
m=B.a.V(d0,m)
m=new Uint32Array((m+2)*4)
k=new Uint32Array(64)
j=new Uint32Array(32)
i=new Uint32Array(64)
h=new Int16Array(53)
g=new Uint8Array(512)
f=new Uint16Array(53)
e=new Uint32Array(54)
k=new A.jq(k,j,i,h,g,f,e,new Uint8Array(512),new A.ey(A.d5(9,36),A.d5(9,36)),new A.ey(A.d5(8,32),A.d5(8,32)),new A.ey(A.d5(9,53),A.d5(9,53)))
j=B.a.n(d0,1)
j=new Uint8Array(d0+j+1024)
i=a6===5
c5=i&&c5>=17
h=A.p1(d1)
k.Q=a6
c9.w=A.vq(d1)
c9.x=a6===0&&d1.f>0
c9.Q=A.p1(d1)
c9.as=a6<3
c8.c=c7.c=i&&d1.r>=2
n.ag()
return new A.iR(c9,n,new A.jo(l,m),k,new A.jn(s),j,c6,o,c5,r,q,p,h,null)},
ei(a,b,c,d){var s=b?1:0,r=s|c<<1|d<<3
a.K(r&255)
a.K(r>>>8&255)
a.K(r>>>16&255)},
qE(a,b,c){var s,r,q=a.length
if(!(b>=0&&b<q))return A.a(a,b)
s=a[b]
for(r=b+1;r<c;++r){if(!(r<q))return A.a(a,r)
if(a[r]!==s)return!1}return!0},
iR:function iR(a,b,c,d,e,f,g,h,i,j,k,l,m,n){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=!0
_.ax=n},
qF(){var s=new Uint32Array(1024),r=new Uint32Array(1024)
return new A.iT(s,r,new Uint32Array(1024))},
iT:function iT(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.e=_.d=0},
m1:function m1(a,b,c,d,e,f,g,h,i,j){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j},
aG(a){return new A.j0(a,null,null)},
tI(a){var s,r
for(s=1,r=0;r<a;++r)s*=2
return s},
oW(a,b,c,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d
if(b>=c)throw A.b(A.aG("Frame header is missing"))
s=a.length
if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]
if((r&8)!==0)throw A.b(A.aG("Reserved bit is set in the frame header"))
q=b+1
p=(r&32)===0
o=!p
if(p){if(q>=c)throw A.b(A.aG("Window descriptor is missing"))
if(!(q<s))return A.a(a,q)
n=a[q];++q
m=A.tI(10+(n>>>3))
l=m+B.a.q(m,8)*(n&7)}else l=0
k=B.V[r&3]
j=q+k
if(j>c)throw A.b(A.aG("Dictionary id is truncated"))
for(i=0,h=0;h<k;++h){p=q+h
if(!(p<s))return A.a(a,p)
i=(i|B.a.B(a[p],h<<3>>>0))>>>0}g=r>>>6
if(g===0)f=o?1:0
else f=B.a.B(1,g)
q=j+f
if(q>c)throw A.b(A.aG("Frame content size is truncated"))
if(f>0){for(h=f-1,e=0;h>=0;--h){if(e>35184372088832)throw A.b(A.aG("Frame content size is too large to decode"))
p=j+h
if(!(p<s))return A.a(a,p)
e=e*256+a[p]}if(f===2)e+=256
d=e}else{q=j
d=null}if(o){d.toString
l=d}if(l>a0)throw A.b(A.i6("Window of "+l+" bytes is above the "+a0+" limit"))
return new A.j1(q-b,l,d,i,(r&4)!==0)},
qI(a,b){var s=b.c
if(s!=null&&a!==s)throw A.b(A.aG("Frame produced "+a+" bytes against the "+A.G(s)+" it declared"))},
j0:function j0(a,b,c){this.a=a
this.b=b
this.c=c},
j1:function j1(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
iZ:function iZ(a,b,c){this.a=a
this.b=b
this.c=c},
qJ(a,b,c,d,e,f){var s,r,q,p,o,n,m
if(c&&b<256)s=0
else if(b>=256&&b<65792)s=1
else s=b<4294967295?2:3
if(f===0)r=0
else if(f<256)r=1
else{q=f<65536?2:3
r=q}a.K(40)
a.K(181)
a.K(47)
a.K(253)
q=c?32:0
a.K((s<<6|q|r|4)>>>0)
if(!c)a.K(e-10<<3>>>0)
p=B.V[r]
for(o=0;o<p;++o)a.K(B.a.bo(f,o<<3>>>0)&255)
n=s===1?b-256:b
m=s===0?1:B.a.B(1,s)
for(o=0;o<m;++o){a.K(B.a.A(n,256))
n=B.a.q(n,256)}},
j_:function j_(a,b,c){this.a=a
this.b=b
this.c=c},
d6(a){return new A.j5(a,null,null)},
oX(a0,a1,a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a
if(a1>=a2)A.uj()
for(s=a3.$flags|0,r=a4;r>=0;--r){s&2&&A.c(a3)
if(!(r<a3.length))return A.a(a3,r)
a3[r]=0}q=A.k(a0,0,null)
if(!(a1>=0&&a1<a0.length))return A.a(a0,a1)
p=(a0[a1]&15)+5
if(p>a5)A.rA(p,a5)
o=B.a.B(1,p)
n=o+1
m=p+1
s=a4+1
l=o
k=4
j=0
i=!1
for(;;){if(!(n>1&&j<=a4))break
if(i){for(h=0,g=3;g===3;){g=A.ms(q,a1,a2,k,2)
k+=2
h+=g}j+=h
if(j>s)A.uy()
if(j>a4)break}f=(l<<1>>>0)-1-n
e=m-1
d=A.ms(q,a1,a2,k,e)
if(d<f){k+=e
c=d}else{c=A.ms(q,a1,a2,k,m)
if(c>=l)c-=f
k+=m}b=c-1
n-=b<0?-b:b
if(n<0)A.tK()
a3.$flags&2&&A.c(a3)
if(!(j>=0&&j<a3.length))return A.a(a3,j)
a3[j]=b;++j
i=b===0
if(n<l){if(n<=1)break
m=B.a.gC(n)-1+1
l=B.a.m(1,m-1)}}if(n!==1)A.tJ()
a=B.a.n(k+7,3)
if(a1+a>a2)A.uk()
return new A.j3(a3,j-1,p,a)},
uH(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j=B.a.B(1,d)
a.b=d
s=a.a
r=$.mZ()
A.mI(b,c,j,e,f)
for(q=f.$flags|0,p=s.$flags|0,o=0;o<j;++o){if(!(o<64))return A.a(e,o)
n=e[o]
if(!(n<256))return A.a(f,n)
m=f[n]
q&2&&A.c(f)
if(!(n<256))return A.a(f,n)
f[n]=m+1
if(!(m>=0&&m<2048))return A.a(r,m)
l=d-r[m]
k=B.a.m(m,l)
p&2&&A.c(s)
if(!(o<s.length))return A.a(s,o)
s[o]=(n|l<<8|k-j<<16)>>>0}},
ms(a,b,c,d,e){var s,r,q,p
if(e===0)return 0
s=b+B.a.n(d,3)
if(s+4<=c)r=a.getUint32(s,!0)
else for(r=0,q=0;q<4;++q){p=s+q
if(p<c)r|=B.a.B(a.getUint8(p),q<<3>>>0)}return(r>>>(d&7)&B.a.m(1,e)-1)>>>0},
mI(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j=c-1
for(s=e.$flags|0,r=a.length,q=d.$flags|0,p=j,o=0;o<=b;++o){if(!(o<r))return A.a(a,o)
n=a[o]
if(n===-1){q&2&&A.c(d)
if(!(p>=0&&p<d.length))return A.a(d,p)
d[p]=o;--p
s&2&&A.c(e)
if(!(o<e.length))return A.a(e,o)
e[o]=1}else{s&2&&A.c(e)
if(!(o<e.length))return A.a(e,o)
e[o]=n}}m=(c>>>1)+(c>>>3)+3
for(l=0,o=0;o<=b;++o){if(!(o<r))return A.a(a,o)
n=a[o]
for(k=0;k<n;++k){q&2&&A.c(d)
if(!(l>=0&&l<d.length))return A.a(d,l)
d[l]=o
do l=(l+m&j)>>>0
while(l>p)}}if(l!==0)A.um()},
uj(){return A.d(A.d6("Table description is empty"))},
uy(){return A.d(A.d6("Zero run runs past the last symbol"))},
tK(){return A.d(A.d6("Probabilities overshoot the table size"))},
tJ(){return A.d(A.d6("Probabilities do not add up to the table size"))},
uk(){return A.d(A.d6("Table description is truncated"))},
um(){return A.d(A.d6("Table spread did not return to its start"))},
rA(a,b){return A.d(A.d6("Accuracy log "+a+" exceeds the "+b+" allowed here"))},
j6:function j6(a){this.a=a
this.b=0},
j3:function j3(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
j5:function j5(a,b,c){this.a=a
this.b=b
this.c=c},
m2(a){return new A.j4(a,null,null)},
mH(a,b,c){var s,r,q,p
if(b<=1)return 5
s=B.a.gC(b-1)-1-2
r=s>=0&&s<a?s:a
s=B.a.gC(b)-1+1
q=B.a.gC(c)-1+2
p=s<q?s:q
if(p>r)r=p
if(r<5)r=5
return r>a?a:r},
mG(a1,a2,a3,a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=a6?-1:1,a0=B.a.ar(a3,a5)
B.a.V(0,a3)
B.a.m(1,62-a5-20)
s=B.a.m(1,20-a5)
r=new A.fY(a5,s)
r.ew(1048576,0,0,a3)
q=B.a.m(1,a5)
for(p=t.L,o=a2.length,n=21-a5,m=q,l=0,k=0,j=0;j<=a4;++j){if(!(j<o))return A.a(a2,j)
i=a2[j]
if(i===a3)return!1
if(i===0){a1.$flags&2&&A.c(a1)
if(!(j<a1.length))return A.a(a1,j)
a1[j]=0
continue}if(i<=a0){a1.$flags&2&&A.c(a1)
if(!(j<a1.length))return A.a(a1,j)
a1[j]=a;--m
continue}p.a(B.N)
r.eN(i)
h=r.f
g=B.a.V(h,s)
if(g<8){f=h-g*s
if(!(g>=0&&g<B.N.length))return A.a(B.N,g)
e=B.N[g]
d=B.a.b3(e,a5)
c=B.a.m(e&q-1,n)
h=!0
if(f<=d)if(f===d){b=r.r
if(b<=c)h=b===c&&r.w!==0}else h=!1
if(h)++g}if(g>k){k=g
l=j}a1.$flags&2&&A.c(a1)
if(!(j<a1.length))return A.a(a1,j)
a1[j]=g
m-=g}if(!(l>=0&&l<a1.length))return A.a(a1,l)
s=a1[l]
if(-m>=B.a.n(s,1))A.uc(a1,a2,a3,a4,a5,a)
else{a1.$flags&2&&A.c(a1)
a1[l]=s+m}return!0},
uc(a2,a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=2097152,a0=B.a.ar(a4,a6),a1=B.a.ar(a4*3,a6+1)
for(s=a2.$flags|0,r=a3.length,q=a4,p=0,o=0;o<=a5;++o){if(!(o<r))return A.a(a3,o)
n=a3[o]
if(n===0){s&2&&A.c(a2)
if(!(o<a2.length))return A.a(a2,o)
a2[o]=0}else if(n<=a0){s&2&&A.c(a2)
if(!(o<a2.length))return A.a(a2,o)
a2[o]=a7;++p
q-=n}else if(n<=a1){s&2&&A.c(a2)
if(!(o<a2.length))return A.a(a2,o)
a2[o]=1;++p
q-=n}else{s&2&&A.c(a2)
if(!(o<a2.length))return A.a(a2,o)
a2[o]=-2}}m=B.a.m(1,a6)
l=m-p
if(l===0)return
if(B.a.V(q,l)>a1){a1=B.a.V(q*3,l*2)
for(k=a2.length,o=0;o<=a5;++o){if(!(o<k))return A.a(a2,o)
if(a2[o]===-2){if(!(o<r))return A.a(a3,o)
j=a3[o]<=a1}else j=!1
if(j){s&2&&A.c(a2)
a2[o]=1;++p
if(!(o<r))return A.a(a3,o)
q-=a3[o]}}l=m-p}m=a5+1
if(p===m){for(i=0,h=0,o=0;o<=a5;++o){if(!(o<r))return A.a(a3,o)
g=a3[o]
if(g>h){h=g
i=o}}if(!(i>=0&&i<a2.length))return A.a(a2,i)
r=a2[i]
s&2&&A.c(a2)
a2[i]=r+l
return}if(q===0){for(r=a2.length,o=0;l>0;){if(!(o>=0&&o<r))return A.a(a2,o)
k=a2[o]
if(k>0){--l
s&2&&A.c(a2)
a2[o]=k+1}o=B.a.A(o+1,m)}return}s=B.a.m(1,20-a6)
f=new A.fY(a6,s)
m=(s>>>1)-1
f.x=m
f.z=f.y=2097151
f.ew(l*s+m,2097151,2097151,q)
for(m=a2.length,o=0;o<=a5;++o){if(!(o<m))return A.a(a2,o)
if(a2[o]===-2){if(!(o<r))return A.a(a3,o)
k=a3[o]
e=B.a.V(f.x,s)
f.eN(k)
d=f.z+f.w
c=f.y+f.r+B.a.q(d,a)
f.z=B.a.A(d,a)
f.y=B.a.A(c,a)
k=f.x+(f.f+B.a.q(c,a))
f.x=k
b=B.a.V(k,s)-e
if(b<1)throw A.b(A.m2("Accuracy of "+a6+" is too small for "+a5+" symbols"))
a2.$flags&2&&A.c(a2)
a2[o]=b}}return},
lw(a,a0,a1,a2,a3){var s,r,q,p,o,n,m,l=B.a.m(1,a3),k=a3-5,j=l+1,i=a3+1,h=a1.length,g=a.$flags|0,f=a0,e=l,d=4,c=0,b=!1
for(;;){if(!(c<=a2&&j>1))break
if(b){s=c
for(;;){if(s<=a2){if(!(s>=0&&s<h))return A.a(a1,s)
r=a1[s]===0}else r=!1
if(!r)break;++s}if(s>a2)break
for(q=c;p=q+24,s>=p;q=p){k|=B.a.m(65535,d)
o=f+1
g&2&&A.c(a)
r=a.length
if(!(f>=0&&f<r))return A.a(a,f)
a[f]=k&255
f=o+1
if(!(o>=0&&o<r))return A.a(a,o)
a[o]=k>>>8&255
k=k>>>16}for(;p=q+3,s>=p;q=p){k|=B.a.m(3,d)
d+=2}k|=B.a.m(s-q,d)
d+=2
if(d>16){o=f+1
g&2&&A.c(a)
r=a.length
if(!(f>=0&&f<r))return A.a(a,f)
a[f]=k&255
f=o+1
if(!(o>=0&&o<r))return A.a(a,o)
a[o]=k>>>8&255
k=k>>>16
d-=16}c=s}s=c+1
if(!(c>=0&&c<h))return A.a(a1,c)
n=a1[c]
m=(e<<1>>>0)-1-j
j-=n<0?-n:n;++n
if(n>=e)n+=m
k=(k|B.a.m(n,d))>>>0
d+=i
if(n<m)--d
b=n===1
if(j<1)throw A.b(A.m2("Probabilities overshoot the table size"))
while(j<e){--i
e=e>>>1}if(d>16){o=f+1
g&2&&A.c(a)
r=a.length
if(!(f>=0&&f<r))return A.a(a,f)
a[f]=k&255
f=o+1
if(!(o>=0&&o<r))return A.a(a,o)
a[o]=k>>>8&255
k=k>>>16
d-=16}c=s}if(j!==1)throw A.b(A.m2("Probabilities do not add up to the table"))
g&2&&A.c(a)
h=a.length
if(!(f>=0&&f<h))return A.a(a,f)
a[f]=k&255
g=f+1
r=B.a.n(k,8)
if(!(g<h))return A.a(a,g)
a[g]=r&255
return f+B.a.n(d+7,3)-a0},
d5(a,b){var s=B.a.m(1,a)
s=new Uint16Array(s)
return new A.j2(s,new Int32Array(b*2))},
j4:function j4(a,b,c){this.a=a
this.b=b
this.c=c},
j2:function j2(a,b){var _=this
_.a=a
_.b=b
_.c=0
_.d=-1},
av(a){return new A.j9(a,null,null)},
qK(){var s=new Uint8Array(256),r=new Int16Array(256),q=new Uint8Array(64),p=new Uint16Array(256),o=new Uint32Array(13),n=new Uint32Array(64)
return new A.ja(s,r,q,p,o,new A.j6(n),new A.eg(new DataView(new ArrayBuffer(0))))},
ve(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b>=c)A.un()
s=a.length
if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]
q=e.a
if(r>=128){p=r-127
o=B.a.n(p+1,1)
n=b+1
if(n+o>c)A.rY()
for(m=q.$flags|0,l=0;l<p;l+=2){k=n+(l>>>1)
if(!(k<s))return A.a(a,k)
j=a[k]
m&2&&A.c(q)
if(!(l<256))return A.a(q,l)
q[l]=j>>>4
k=l+1
if(k<p){if(!(k<256))return A.a(q,k)
q[k]=j&15}}i=1+o}else{s=b+1
if(s+r>c)A.rS()
p=A.tP(a,s,r,q,e)
i=1+r}A.rL(d,q,p,e.e)
return i},
tP(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j=A.oX(a,b,b+c,e.b,255,6),i=e.f
A.uH(i,j.a,j.b,j.c,e.c,e.d)
s=e.r
r=j.d
if(!s.cI(a,b+r,c-r))A.ur()
q=i.a
p=i.b
o=s.cz(p)
n=s.cz(p)
if(s.r||s.b>s.w)A.us()
for(i=q.length,m=0;;){if(m+2>=256)A.oF()
if(!(o>=0&&o<i))return A.a(q,o)
l=q[o]
k=m+1
d.$flags&2&&A.c(d)
if(!(m<256))return A.a(d,m)
d[m]=l&255
o=(l>>>16)+s.cz(l>>>8&255)
s.dT()
if(s.r||s.b>s.w){if(!(n>=0&&n<i))return A.a(q,n)
l=q[n]
m=k+1
d.$flags&2&&A.c(d)
if(!(k<256))return A.a(d,k)
d[k]=l&255
break}if(k+2>=256)A.oF()
if(!(n>=0&&n<i))return A.a(q,n)
l=q[n]
m=k+1
d.$flags&2&&A.c(d)
if(!(k<256))return A.a(d,k)
d[k]=l&255
n=(l>>>16)+s.cz(l>>>8&255)
s.dT()
if(s.r||s.b>s.w){if(!(o<i))return A.a(q,o)
l=q[o]
k=m+1
d.$flags&2&&A.c(d)
if(!(m<256))return A.a(d,m)
d[m]=l&255
m=k
break}}return m},
rL(a,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b
if(a1<1||a1>=256)A.ut(a1)
for(s=0,r=0;r<a1;++r){if(!(r<256))return A.a(a0,r)
q=a0[r]
if(q>11)A.uv(q)
if(q>0)s+=B.a.m(1,q-1)}if(s===0)A.t_()
p=B.a.gC(s)-1+1
if(p>11)A.ul(p)
o=B.a.m(1,p)
n=o-s
if(n<=0||(n&n-1)>>>0!==0)A.uw()
m=B.a.gC(n)
a0.$flags&2&&A.c(a0)
if(!(a1>=0&&a1<256))return A.a(a0,a1)
a0[a1]=m-1+1
l=a.c=a1+1
for(m=a2.$flags|0,q=12;q>=0;--q){m&2&&A.c(a2)
if(!(q<13))return A.a(a2,q)
a2[q]=0}for(k=0;k<l;++k){if(!(k<256))return A.a(a0,k)
q=a0[k]
if(q>0){if(!(q<13))return A.a(a2,q)
j=a2[q]
i=B.a.m(1,q-1)
m&2&&A.c(a2)
if(!(q<13))return A.a(a2,q)
a2[q]=j+i}}h=a2[1]
if(h<2||(h&1)!==0)A.uu(h)
for(m=a2.$flags|0,g=0,q=1;q<=p;++q){if(!(q<13))return A.a(a2,q)
f=a2[q]
m&2&&A.c(a2)
if(!(q<13))return A.a(a2,q)
a2[q]=g
g+=f}if(g!==o)A.ux()
e=a.a
a.b=p
for(m=a2.$flags|0,j=e.$flags|0,i=p+1,k=0;k<l;++k){if(!(k<256))return A.a(a0,k)
q=a0[k]
if(q===0)continue
d=(k|i-q<<8)>>>0
f=B.a.m(1,q-1)
if(!(q<13))return A.a(a2,q)
c=a2[q]
for(r=0;r<f;++r){b=c+r
j&2&&A.c(e)
if(!(b<2048))return A.a(e,b)
e[b]=d}m&2&&A.c(a2)
if(!(q<13))return A.a(a2,q)
a2[q]=c+f}},
oK(a,b,c,d,e,f,g){var s,r,q,p,o,n,m
if(g===0){s=new A.eg(new DataView(new ArrayBuffer(0)))
if(!s.cI(b,c,d)||!s.gfv())A.rZ()
return}s=new A.eg(new DataView(new ArrayBuffer(0)))
if(!s.cI(b,c,d))A.ue()
r=a.a
for(q=32-a.b,p=0;p<g;++p){if(s.r||s.b>s.w)A.uf()
o=s.a
n=s.b
o=B.a.aj(B.a.m(o,n),q)
if(!(o<2048))return A.a(r,o)
m=r[o]
o=f+p
e.$flags&2&&A.c(e)
if(!(o>=0&&o<e.length))return A.a(e,o)
e[o]=m&255
s.b=n+(m>>>8)
s.dT()}if(!s.gfv())A.ug()},
un(){return A.d(A.av("Tree description is empty"))},
rY(){return A.d(A.av("Direct weights are truncated"))},
rS(){return A.d(A.av("Compressed weights are truncated"))},
ur(){return A.d(A.av("Weight bitstream is empty or unterminated"))},
us(){return A.d(A.av("Weight bitstream lacks its two initial states"))},
oF(){return A.d(A.av("Too many weights"))},
t_(){return A.d(A.av("Every weight is zero"))},
uw(){return A.d(A.av("Weights do not complete a Huffman tree"))},
ux(){return A.d(A.av("Weights do not fill the table exactly"))},
ue(){return A.d(A.av("Stream is empty or unterminated"))},
rZ(){return A.d(A.av("Stream owes no symbol but carries bits"))},
uf(){return A.d(A.av("Stream is shorter than its literals"))},
ug(){return A.d(A.av("Stream length does not match its literals"))},
ut(a){return A.d(A.av("Weight count "+a+" is out of range"))},
uv(a){return A.d(A.av("Weight "+a+" exceeds the longest code allowed"))},
uu(a){return A.d(A.av("A complete tree needs an even count of two or more longest codes, not "+a))},
ul(a){return A.d(A.av("Table log "+a+" is too large"))},
jb:function jb(a){this.a=a
this.c=this.b=0},
j9:function j9(a,b,c){this.a=a
this.b=b
this.c=c},
ja:function ja(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
nJ(){var s=new Uint16Array(256),r=new Uint8Array(256),q=new Uint8Array(1024),p=new Uint32Array(256),o=new Uint32Array(514),n=new Uint16Array(514),m=new Uint8Array(514),l=new Uint16Array(514),k=new Uint32Array(192),j=new Uint32Array(192),i=new Uint32Array(14),h=new Uint16Array(12)
return new A.j7(s,r,q,p,o,n,m,l,k,j,i,h,new Uint16Array(12))},
j8:function j8(a,b,c){this.a=a
this.b=b
this.c=c},
j7:function j7(a,b,c,d,e,f,g,h,i,j,k,l,m){var _=this
_.a=a
_.b=b
_.c=!1
_.d=c
_.e=d
_.r=_.f=0
_.w=e
_.x=f
_.y=g
_.z=h
_.Q=i
_.as=j
_.at=k
_.ax=l
_.ay=m
_.ch=!1},
qO(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f
if(a<7||b<27)return null
s=7-(a/3|0)
r=b-s
if(r<6)r=6
else if(r>30)r=30
q=a>=8?32:64
if(a<4)p=4
else p=a>8?8:a
if(p>r)p=r
o=r-p
n=A.qN(q,s)
m=A.m0()
l=new Int32Array(64)
k=new Int32Array(64)
j=new Uint32Array(64)
i=B.a.m(1,o+p)
h=new Uint32Array(i)
i=new Uint32Array(i)
g=B.a.m(1,o)
f=new A.jc(q,p,o,b,h,i,new Uint8Array(g),m,l,k,j,n)
f.ax=A.nK(q,s,32)
return f},
qN(a,b){return A.nK(a,b,0)},
nK(a,b,c){var s,r,q,p,o=a<64?a:64,n=b>0&&b<=o?o-b:0
for(s=n+b,r=c+32,q=n,p=0;q<s;++q)if(q>=c&&q<r)p=(p|B.a.m(1,q-c))>>>0
return p},
qL(a,b,c,d,e){return A.mJ(a,b,c,d,e)},
qM(a,b,c,d,e){var s,r,q,p=a.length,o=0
for(;;){s=b-o
r=!1
if(s>c){q=d-o
if(q>e){--s
if(!(s>=0&&s<p))return A.a(a,s)
s=a[s];--q
if(!(q>=0&&q<p))return A.a(a,q)
q=s===a[q]
s=q}else s=r}else s=r
if(!s)break;++o}return o},
jd:function jd(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.f=_.e=_.d=0},
jl:function jl(){var _=this
_.a=null
_.f=_.e=_.d=_.c=_.b=0},
jc:function jc(a,b,c,d,e,f,g,h,i,j,k,l){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.x=h
_.y=i
_.z=j
_.Q=k
_.as=0
_.at=l
_.ch=_.ay=_.ax=0
_.CW=1},
vp(a){if(a<-131072)return-131072
if(a===0)return 3
return a>22?22:a},
p1(a){return a.a===5&&a.r>=2?a.r+5:6},
vq(a){var s
if(a.a!==5)return 64
s=a.r
if(s===0)s=32
else s=s===2?16:8
return s},
vr(a,b){var s,r,q,p,o,n,m,l,k,j,i=A.vp(a),h=b<=262144?1:0,g=b<=131072?1:0,f=b<=16384?1:0,e=B.ej[h+g+f]
h=i<0
s=(h?0:i)*7
g=s+6
if(!(g>=0&&g<161))return A.a(e,g)
r=e[g]
if(!(s>=0&&s<161))return A.a(e,s)
q=e[s]
g=s+1
if(!(g<161))return A.a(e,g)
p=e[g]
g=s+2
if(!(g<161))return A.a(e,g)
o=e[g]
n=6
for(;;){if(!(n<31&&B.a.B(1,n)<b))break;++n}if(q>n)q=n
m=q+1
if(o>m)o=m
l=p-(r>=5?1:0)
if(l>q)p-=l-q
if(q<10)q=10
if(!(r<9))return A.a(B.at,r)
g=B.at[r]
f=s+3
if(!(f<161))return A.a(e,f)
f=e[f]
if(h)h=-i
else{h=s+5
if(!(h<161))return A.a(e,h)
h=e[h]}k=B.e8[r]
j=s+4
if(!(j<161))return A.a(e,j)
return new A.je(g,q,o,p,f,h,k,e[j],r+1)},
je:function je(a,b,c,d,e,f,g,h,i){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i},
bf(a){return new A.jh(a,null,null)},
tx(){return A.d(A.bf("Literals section is empty"))},
mr(){return A.d(A.bf("Literals header is truncated"))},
ot(){return A.d(A.bf("Literals are larger than a block"))},
u_(){return A.d(A.bf("RLE literal byte is missing"))},
tM(){return A.d(A.bf("Raw literals are truncated"))},
rP(){return A.d(A.bf("Coded literals are truncated"))},
uo(){return A.d(A.bf("Treeless literals without an earlier tree"))},
tw(){return A.d(A.bf("Literal streams are missing"))},
t1(){return A.d(A.bf("Four streams need at least ten bytes"))},
t2(){return A.d(A.bf("Four streams need at least six literals"))},
tt(){return A.d(A.bf("Jump table declares an empty stream"))},
tu(){return A.d(A.bf("Jump table overruns the streams"))},
jh:function jh(a,b,c){this.a=a
this.b=b
this.c=c},
jf:function jf(a,b,c,d,e){var _=this
_.a=a
_.c=_.b=0
_.d=b
_.e=c
_.f=d
_.r=e
_.w=!1},
nL(a,b){var s=b<256?0:6,r=b>=1024?1:0,q=b>=16384?1:0
return a+s+3+r+q},
bP(a,b,c,d,e,f){var s,r,q=e>31?1:0,p=e>4095?1:0,o=1+q+p
if(o===1){a.$flags&2&&A.c(a)
if(!(b<a.length))return A.a(a,b)
a[b]=(f|e<<3)>>>0}else{s=f|(o===2?1:3)<<2|e<<4
for(q=a.$flags|0,r=0;r<o;++r){p=b+r
q&2&&A.c(a)
if(!(p<a.length))return A.a(a,p)
a[p]=s&255
s=s>>>8}}if(f===1){q=b+o
if(!(d>=0&&d<c.length))return A.a(c,d)
p=c[d]
a.$flags&2&&A.c(a)
if(!(q<a.length))return A.a(a,q)
a[q]=p
return o+1}if(e>0){q=b+o
B.d.F(a,q,q+e,c,d)}return o+e},
nM(a,b,c,d,e,f,g){var s,r,q,p,o,n,m,l
if(e===3){s=c<256||g?0:1
r=10}else if(e===4){s=2
r=14}else{s=3
r=18}for(q=4+r,p=1,o=0;o<q;++o)p*=2
n=f+(s<<2>>>0)+c*16+d*p
for(q=a.$flags|0,o=0;o<e;++o){m=b+o
l=B.a.A(n,256)
q&2&&A.c(a)
if(!(m<a.length))return A.a(a,m)
a[m]=l
n=B.a.q(n,256)}},
jg:function jg(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.r=_.f=_.e=!1
_.w=64
_.z=_.y=_.x=!1
_.Q=6
_.as=!1},
jk(a){var s=a.a
return(s===2||s===3)&&a.b<=14},
nO(a){var s=a.a
return(s===2||s===3)&&a.b>14},
d7(a){var s=a.e
if(s<4)return 4
return s>6?6:s},
qQ(a){var s,r=B.a.B(1,a.e)
if(a.a>=4)return r
s=B.a.B(1,A.d7(a))
return r<s?r:s},
jj(a,b){var s,r,q,p,o
for(s=a.length,r=a.$flags|0,q=0;q<s;++q){p=a[q]
o=p<=b?0:p-b
r&2&&A.c(a)
a[q]=o}},
nN(a,b){var s,r,q,p,o,n
for(s=a.length,r=a.$flags|0,q=b+2,p=0;p<s;++p){o=a[p]
if(o===1)continue
n=o<q?0:o-b
r&2&&A.c(a)
a[p]=n}},
qP(a,b,c,d,e){var s,r,q,p=a.length,o=0
for(;;){s=b-o
r=!1
if(s>d){q=c-o
if(q>e){--s
if(!(s>=0&&s<p))return A.a(a,s)
s=a[s];--q
if(!(q>=0&&q<p))return A.a(a,q)
q=s===a[q]
s=q}else s=r}else s=r
if(!s)break;++o}return o},
ji:function ji(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p
_.ch=q
_.CW=0
_.cx=r
_.cy=s
_.db=a0
_.dx=a1
_.dy=a2
_.fr=a3
_.fx=a4
_.fy=a5
_.go=a6
_.id=a7
_.k1=a8
_.k2=a9
_.k3=b0
_.k4=b1
_.ok=b2
_.p1=null
_.R8=_.p4=_.p3=_.p2=0
_.rx=_.RG=!1},
m3(a,b,c){var s,r,q,p,o,n,m,l
for(s=a.$flags|0,r=b==null,q=0,p=0;p<c;++p){if(r)o=0
else{n=b.b
m=p*2
if(!(m<n.length))return A.a(n,m)
o=B.a.n(n[m]+65536-1,16)}l=o!==0?B.a.m(1,10-o):1
s&2&&A.c(a)
if(!(p<a.length))return A.a(a,p)
a[p]=l
q+=l}return q},
m4(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q)r+=a[q]
return r},
jm:function jm(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.w=_.r=_.f=_.e=0
_.x=e
_.y=f
_.z=g
_.Q=h
_.ch=_.ay=_.ax=_.at=_.as=0
_.CW=!1
_.dx=_.db=_.cy=_.cx=null},
p3(a,b,c){var s,r,q
if(b>3){s=a[1]
a.$flags&2&&A.c(a)
a[2]=s
a[1]=a[0]
a[0]=b-3
return}s=c?1:0
r=b-1+s
if(r===0)return
if(r===3)q=a[0]-1
else{if(!(r>=0&&r<3))return A.a(a,r)
q=a[r]}if(r>=2){s=a[1]
a.$flags&2&&A.c(a)
a[2]=s}s=a[0]
a.$flags&2&&A.c(a)
a[1]=s
a[0]=q},
vs(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j=c.f
for(s=j.length,r=d;r<e;++r){q=r<<2>>>0
p=q+2
if(!(p<s))return A.a(j,p)
o=j[p]
if(!(q<s))return A.a(j,q)
n=j[q]===0
if(o<=3){m=o-1
l=m+(n?1:0)
if(l===3)k=b[0]-1
else{if(!(l>=0&&l<3))return A.a(b,l)
k=b[l]}l=m+(n?1:0)
if(l===3)m=a[0]-1
else{if(!(l>=0&&l<3))return A.a(a,l)
m=a[l]}if(m!==k){j.$flags&2&&A.c(j)
j[p]=k+3}}A.p3(a,j[p],n)
A.p3(b,o,n)}},
jn:function jn(a){var _=this
_.a=a
_.b=0
_.f=_.e=_.d=_.c=$},
aw(a){return new A.js(a,null,null)},
u9(){return A.d(A.aw("Sequences section is empty"))},
oB(){return A.d(A.aw("Sequence count is truncated"))},
t0(){return A.d(A.aw("Extraneous data present in the sequences section"))},
rT(){return A.d(A.aw("Compression modes byte is missing"))},
tX(){return A.d(A.aw("Reserved bits in the compression modes"))},
u8(){return A.d(A.aw("Sequence bitstream is missing"))},
rI(){return A.d(A.aw("Block output is larger than a block"))},
u1(){return A.d(A.aw("RLE table symbol is missing"))},
tU(){return A.d(A.aw("Repeat mode with no table to repeat"))},
tF(a){return A.d(A.aw("Sequences reach outside the block: "+a.l(0)))},
u0(a){return A.d(A.aw("RLE table symbol "+a+" is too large"))},
js:function js(a,b,c){this.a=a
this.b=b
this.c=c},
jp:function jp(){},
p2(a){var s
if(a<64){s=$.n0()
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]}else s=A.ds(a)+19
return s},
mF(a){var s
if(a<128){s=$.n1()
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]}else s=A.ds(a)+36
return s},
m5(a,b,c,d,e,f,g,h){var s,r,q,p,o,n,m,l
for(s=b.length,r=0,q=0;q<=c;++q){if(!(q<s))return A.a(b,q)
if(b[q]!==0)r=q}if(a===1)p=0
else if(a===0)p=A.nQ(e,f,b,r)
else{o=A.nP(d.r?d.b:d.a,b,r)
if(o<0)return h*10
p=B.a.n(o,8)}for(n=g==null,q=0;q<=r;++q){if(!(q<s))return A.a(b,q)
m=b[q]
if(m!==0){if(n)l=q
else{if(!(q<g.length))return A.a(g,q)
l=g[q]}p+=m*l}}return p>>>3},
nQ(a,b,c,d){var s,r,q,p,o,n,m,l,k=8-b
for(s=a.length,r=c.length,q=0,p=0;p<=d;++p){if(!(p<s))return A.a(a,p)
o=a[p]
if(!(p<r))return A.a(c,p)
n=c[p]
m=$.mY()
l=B.a.m(o!==-1?o:1,k)
if(!(l<m.length))return A.a(m,l)
q+=n*m[l]}return q>>>8},
qR(a,b,c){var s,r,q,p,o,n
for(s=a.length,r=0,q=0;q<=b;++q){if(!(q<s))return A.a(a,q)
p=a[q]
o=B.a.V(256*p,c)
if(p!==0&&o===0)o=1
n=$.mY()
if(!(o>=0&&o<n.length))return A.a(n,o)
r+=p*n[o]}return r>>>8},
nP(a,b,c){var s,r,q,p,o,n,m,l,k,j,i
if(a.d<c)return-1
s=a.c
r=s+1<<8>>>0
for(q=a.b,p=q.length,o=b.length,n=0,m=0;m<=c;++m){if(!(m<o))return A.a(b,m)
l=b[m]
if(l===0)continue
k=m*2
if(!(k<p))return A.a(q,k)
j=q[k]
k=B.a.n(j,16)+1
i=(k<<8>>>0)-B.a.b3((k<<16>>>0)-(j+B.a.m(1,s))<<8>>>0,s)
if(i>=r)return-1
n+=l*i}return n},
jr:function jr(a,b,c){this.a=a
this.b=b
this.c=c},
jo:function jo(a,b){var _=this
_.a=a
_.e=0
_.f=b
_.r=0},
ey:function ey(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.e=_.d=_.c=!1},
jq:function jq(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=3
_.ax=_.at=_.as=0},
mK(a,b){var s
if(b===0)s=a
else{s=32-b
if(!(s>=0&&s<33))return A.a(B.C,s)
s=B.C[s]
if(!(b>=0&&b<33))return A.a(B.C,b)
s=((a&s-1)>>>0)*B.C[b]}return s},
D(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i,h,g=a.getUint32(b,!0),f=a.getUint32(b+4,!0),e=c===4?2654435761:3474701532
if(!(c<9))return A.a(B.av,c)
s=B.av[c]
r=g&65535
q=g>>>16
p=f&65535
o=s&65535
n=s>>>16
m=e&65535
l=r*o
k=B.a.q(l,65536)+r*n+q*o
j=B.a.q(k,65536)+r*m+q*n+p*o
i=(j&65535)+(B.a.q(j,65536)+r*(e>>>16)+q*m+p*n+(f>>>16)*o&65535)*65536
if(d>=32)return B.a.aj(i,d-32)
h=32-d
if(!(h<33))return A.a(B.C,h)
return i*B.C[h]+B.a.aj((l&65535)+(k&65535)*65536,d)},
vt(a,b){var s=a&65535,r=b&65535
return s*r+((a>>>16)*r+s*(b>>>16)&65535)*65536>>>0},
mJ(a,b,c,d,e){var s,r,q,p=0
for(;;){s=c+p
if(!(s+4<=e&&b.getUint32(s,!0)===b.getUint32(d+p,!0)))break
p+=4}s=a.length
for(;;){r=c+p
if(r<e){if(!(r>=0&&r<s))return A.a(a,r)
r=a[r]
q=d+p
if(!(q>=0&&q<s))return A.a(a,q)
q=r===a[q]
r=q}else r=!1
if(!r)break;++p}return p},
fY:function fY(a,b){var _=this
_.a=a
_.b=b
_.z=_.y=_.x=_.w=_.r=_.f=_.e=_.d=_.c=0},
jt:function jt(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.y=_.x=_.w=_.r=_.f=_.e=_.d=0
_.z=!1},
qH(a){return a.length<B.a.n(J.pL(B.d.gR(a)),1)?new Uint8Array(A.T(a)):a},
qG(a,b,c){var s=B.a.q(b+2,3)*c
if(s>268435456)s=268435456
return a<s?a:s},
iV(a,b){var s,r,q,p,o=a.length
if(!(b>=0&&b<o))return A.a(a,b)
s=a[b]
r=b+1
if(!(r<o))return A.a(a,r)
r=a[r]
q=b+2
if(!(q<o))return A.a(a,q)
q=a[q]
p=b+3
if(!(p<o))return A.a(a,p)
return(s|r<<8|q<<16|a[p]<<24)>>>0},
iU:function iU(a,b){this.a=a
this.b=b},
iX:function iX(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
iW:function iW(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
iY:function iY(a,b){this.a=a
this.b=b},
oL(a,b,c){var s,r,q,p="The decoded data is larger than the "
if(b==null)return c.$1(a)
s=new A.dX(a,b,a.a)
r=null
try{r=c.$1(s)}catch(q){if(s.e)throw A.b(A.i6(p+A.G(b)+" bytes allowed"))
throw q}if(s.e)throw A.b(A.i6(p+A.G(b)+" bytes allowed"))
return r},
dX:function dX(a,b,c){var _=this
_.b=a
_.c=b
_.d=0
_.e=!1
_.a=c},
rn(a,b){return new A.bR(a,b)},
ou(a,b){var s=a&65535,r=b&65535
return s*r+((a>>>16)*r+s*(b>>>16)<<16>>>0)>>>0},
m0(){var s=new A.iI(0,0,new A.bR(0,0),new A.bR(0,0),new A.bR(0,0),new A.bR(0,0),new A.bR(0,0),new Uint8Array(32))
s.ag()
return s},
qC(a,b,c){var s=$.hC()
s.a=b
s.b=c
s.a_(3266489917,668265295)
a.N(0,s.a,s.b)
a.aE(31)
a.a_(2654435761,2246822535)},
bR:function bR(a,b){this.a=a
this.b=b},
iI:function iI(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.x=_.w=0
_.y=h
_.z=$},
i5(a){return new A.bW(a,null,null)},
lG(a){return new A.dC(a,null,null)},
i6(a){return new A.eZ(a,null,null)},
bW:function bW(a,b,c){this.a=a
this.b=b
this.c=c},
dC:function dC(a,b,c){this.a=a
this.b=b
this.c=c},
eZ:function eZ(a,b,c){this.a=a
this.b=b
this.c=c},
dG:function dG(a,b){this.a=a
this.b=b},
oP(a,b,c,d){var s,r,q,p=c,o=new A.jI($.mk)
$.mk=o
try{if(d.$0())return!0
if(p){r=A.i5("Invalid "+a+" data")
throw A.b(r)}return!1}catch(q){s=A.a3(q)
if(!A.oS(s))throw q
r=s instanceof A.eZ
if(r)throw q
if(s instanceof A.dC){if(b&&c)throw q
if(c){r=A.i5(s.a)
throw A.b(r)}return!1}if(s instanceof A.bW){if(p)throw q
return!1}if(p){r=A.i5("Invalid "+a+" data: "+A.G(s))
throw A.b(r)}return!1}finally{$.mk=o.a}},
oS(a){return a instanceof A.bW||a instanceof A.dC||a instanceof A.h||t.G.b(a)||t.c.b(a)},
jI:function jI(a){this.a=a},
dQ(a,b,c,d){var s,r,q,p,o=new A.fm(b)
if(d==null)d=0
A.aD(d,"offset")
if(d<0)d=0
else{s=a.length
if(d>s)d=s}r=a.length-d
if(c==null)c=r
if(c<0||c>r)c=r
q=t.p.b(a)?a:new Uint8Array(A.T(a))
p=J.ck(B.d.gR(q),q.byteOffset+d,c)
o.b=p
o.d=p.length
return o},
fm:function fm(a){var _=this
_.b=null
_.c=0
_.d=$
_.a=a},
fn:function fn(){},
e7(a,b){var s=b==null?32768:b
return new A.bc(new Uint8Array(s),a)},
bc:function bc(a,b){this.b=0
this.c=a
this.a=b},
c3:function c3(){},
as(b1,b2,b3,b4,b5,b6,b7,b8){var s=0,r=A.x(t.cH),q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0
var $async$as=A.y(function(b9,c0){if(b9===1)return A.u(c0,r)
for(;;)switch(s){case 0:a4=new A.lb(b5,b7)
a4.$2(0,"inspectingApk")
if(b6.a===0)throw A.b(B.aN)
s=3
return A.j(A.dB(b1),$async$as)
case 3:p=c0
o=p.d
if(!o.ae("AndroidManifest.xml")||!o.ae("assets/dynamic.rsb.smf"))throw A.b(B.aJ)
a5=A
s=4
return A.j(p.af("AndroidManifest.xml",4194304),$async$as)
case 4:n=a5.lF(c0)
if(!B.e.ac(n.gaW(),"com.popcap.pvz2cthd")||n.gcu()<24||n.gcm()===!1)throw A.b(A.b1("unsupportedApk","Unsupported manifest: package="+n.gaW()+", minSdk="+n.gcu()+", extractNativeLibs="+A.G(n.gcm()),null))
a5=n.gbr()!=="com.talkweb.securitypay.HookApplication"
if(a5){s=5
break}else c0=a5
s=6
break
case 5:s=7
return A.j(A.eH(p,b1,b8.d),$async$as)
case 7:c0=!c0
case 6:if(c0)throw A.b(B.aF)
s=8
return A.j(A.eK(p,n.gbr(),b5),$async$as)
case 8:m=c0
s=9
return A.j(A.kF(p,b5),$async$as)
case 9:l=c0
k=t.N
j=t.p
i=A.am(k,j)
if(o.ae("lib/armeabi-v7a/libSrc.so"))i.i(0,"lib/armeabi-v7a/libSignatureHook.so",b8.b)
if(o.ae("lib/arm64-v8a/libSrc.so"))i.i(0,"lib/arm64-v8a/libSignatureHook.so",b8.c)
if(i.a===0)throw A.b(B.aK)
s=10
return A.j(A.hx(p,b5),$async$as)
case 10:h=c0
A.an(b5)
a4.$2(0.06,"unpackingRsb")
s=11
return A.j(A.kN(p,b6,new A.l8(a4)),$async$as)
case 11:g=c0
o=A.am(k,j)
o.i(0,"AndroidManifest.xml",n.jT(m))
o.i(0,"assets/dynamic.rsb.smf",g)
o.i(0,"assets/dynamic.rsb.tag.smf",new Uint8Array(A.T(B.F.I(A.bt(B.b5.I(g).a).toUpperCase()))))
o.i(0,l,b8.a)
o.b6(0,i)
o.b6(0,h.a)
i=A.am(k,k)
for(j=o.$ti.h("a8<1,2>"),f=new A.a8(o,j).gE(0),e=t.L;f.u();){d=f.d
c=d.a
b=e.a(d.b)
a=new A.co()
a0=B.r.b9(a).a
if(a0.w)A.d(A.O("Hash.add() called after close()."))
a0.r=a0.r+b.length
a0.bC(b)
a0.a1()
i.i(0,c,A.bt(a.a.a))}k=A.am(k,t.S)
for(f=p.c,c=f.length,a1=0;a1<c;++a1){d=f[a1]
k.i(0,d.a,d.c)}s=12
return A.j(b1.Z(0),$async$as)
case 12:f=c0
c=A.i([],t.u)
for(j=new A.a8(o,j).gE(0);j.u();){d=j.d
b=k.t(0,d.a)
if(b==null)b=0
c.push(new A.a2(b,d.b.length))}s=13
return A.j(b3.$1(A.uQ(f,c)),$async$as)
case 13:A.an(b5)
a4.$2(0.46,"writingApk")
s=14
return A.j(p.aD(b2,o,b5,new A.l9(a4)),$async$as)
case 14:a4.$2(0.75,"signing")
s=15
return A.j(A.bv(b2,b4,b5,new A.la(a4)),$async$as)
case 15:s=16
return A.j(b2.S(),$async$as)
case 16:a4.$2(0.97,"verifyingApk")
s=17
return A.j(A.dB(b2),$async$as)
case 17:a2=c0
o=new A.a8(i,i.$ti.h("a8<1,2>")).gE(0)
case 18:if(!o.u()){s=19
break}k=o.d
k.toString
j=b5.$0()
if(j==null?!1:j)A.d(B.k)
a5=e
s=20
return A.j(a2.af(k.a,268435456),$async$as)
case 20:j=a5.a(c0)
a=new A.co()
i=B.r.b9(a).a
if(i.w)A.d(A.O("Hash.add() called after close()."))
i.r=i.r+j.length
i.bC(j)
i.a1()
if(A.bt(a.a.a)!==k.b)throw A.b(B.a0)
s=18
break
case 19:a5=A
s=21
return A.j(a2.jI("AndroidManifest.xml"),$async$as)
case 21:a3=a5.lF(c0)
if(a3.gbr()!=="com.talkweb.securitypay.HookApplication"||a3.gaW()!==n.gaW())throw A.b(B.a0)
a4.$2(1,"verifyingApk")
o=n.gaW()
k=n.bp("manifest","versionName")
k=k==null?null:J.bT(k)
if(k==null)k=""
j=n.gdX()
i=A.bt(B.r.I(b4.c).a)
f=A.q(b6).h("aR<1>")
f=A.aT(new A.aR(b6,f),f.h("l.E"))
f.$flags=1
a5=A
a6=o
a7=k
a8=j
a9=i
b0=f
s=22
return A.j(b2.Z(0),$async$as)
case 22:q=new a5.eS(a6,a7,a8,a9,b0,c0,h.b)
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$as,r)},
eK(a,b,c){var s=0,r=A.x(t.N),q,p,o,n,m,l,k,j,i,h,g,f
var $async$eK=A.y(function(d,e){if(d===1)return A.u(e,r)
for(;;)switch(s){case 0:if(b==="com.talkweb.securitypay.TwApplication"||b==="com.talkweb.securitypay.HookApplication"){q=b
s=1
break}p=a.c
o=A.M(p)
n=o.h("ae<1>")
p=A.aT(new A.ae(p,o.h("t(1)").a(new A.l3()),n),n.h("l.E"))
p.$flags=1
m=p
p=t.N
l=new A.l4(A.am(p,t.W),m,c,a)
k=A.aS(p)
j=b
case 3:if(!(j!=="com.talkweb.securitypay.TwApplication")){s=5
break}if(j.length===0||k.a>=16||!k.k(0,j))throw A.b(B.aI)
s=6
return A.j(l.$1(j),$async$eK)
case 6:i=e
if(!i.c||i.b==null){p=i.e
if(p==null)p="unknown superclass"
throw A.b(A.b1("unsupportedApk","Unsupported Application initializer: "+j+" ("+p+")",null))}p=i.b
p.toString
case 4:j=p
s=3
break
case 5:s=7
return A.j(l.$1("com.talkweb.securitypay.TwApplication"),$async$eK)
case 7:p=m.length,h=0
case 8:if(!(h<m.length)){s=10
break}g=m[h]
o=c.$0()
if(o==null?!1:o)A.d(B.k)
f=A
s=11
return A.j(a.af(g.a,33554432),$async$eK)
case 11:if(f.uY(e,k))throw A.b(B.aL)
case 9:m.length===p||(0,A.W)(m),++h
s=8
break
case 10:q=b
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$eK,r)},
hx(b0,b1){var s=0,r=A.x(t.dQ),q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9
var $async$hx=A.y(function(b3,b4){if(b3===1)return A.u(b4,r)
for(;;)switch(s){case 0:a6=A.am(t.N,t.p)
a7=A.aJ("^lib/([^/]+)/libSrc\\.so$",!0)
a8=!0
a9=null
l=b0.c,k=l.length,j=0,i=0
case 3:if(!(i<k)){s=5
break}p=l[i]
o=a7.cq(p.a)
if(o==null){s=4
break}h=b1.$0()
if(h==null?!1:h)A.d(B.k);++j
s=6
return A.j(b0.af(p.a,268435456),$async$hx)
case 6:n=b4
try{h=o.b
if(1>=h.length){q=A.a(h,1)
s=1
break}h=h[1]
h.toString
m=A.vc(n,h)
if(m.b!=="structural"){if(a9!=null&&a9!==m.b)throw A.b(B.aH)
a9=m.b}if(a8)J.dt(a6,p.a,m.a)}catch(b2){if(A.a3(b2) instanceof A.dx){a8=!1
J.n4(a6)}else throw b2}case 4:++i
s=3
break
case 5:if(j===0)throw A.b(B.aG)
h=t.L,f=0,e=!1,i=0
case 7:if(!(i<k)){s=9
break}d=A.aJ("^classes(\\d*)\\.dex$",!0)
c=l[i].a
if(!d.b.test(c)){s=8
break}d=b1.$0()
if(d==null?!1:d)A.d(B.k)
s=10
return A.j(b0.af(c,33554432),$async$hx)
case 10:n=b4
b=A.mo(n).a
e=B.d6.bV(e,b.e||b.d)
d=b.b
if(d===0){s=8
break}f+=d
if(!b.c||f!==1){a8=!1
J.n4(a6)}if(a8){a=A.mo(n)
a0=a.b
d=a.a
if(!d.c||a0==null)A.d(A.b1("unsupportedApk","Unsupported APK library-loader DEX ("+d.a+"; "+d.b+" target definitions)",null))
a1=new Uint8Array(A.T(n))
if(!d.d){d=a0.c
B.d.H(a1,d+16,d+20,B.dm)
a2=h.a(A.E(a1,32,null))
a3=new A.co()
a4=B.a8.b9(a3).a
if(a4.w)A.d(A.O("Hash.add() called after close()."))
a4.r=a4.r+a2.length
a4.bC(a2)
a4.a1()
B.d.H(a1,12,32,a3.a.a)
a2=A.k(a1,0,null)
a4=A.of(a1,12)
a2.$flags&2&&A.c(a2,11)
a2.setUint32(8,a4,!0)
a5=A.mo(a1)
a2=a5.a
a4=!0
if(a2.c)if(a2.d){a2=a5.b
d=(a2==null?null:a2.c)!==d}else d=a4
else d=a4
if(d)A.d(B.aE)}J.dt(a6,c,a1)}case 8:++i
s=7
break
case 9:if(f!==1)a8=!1
if(!a8&&e)throw A.b(B.aQ)
A.an(b1)
l=a8?a6:B.ew
q=new A.ha(l,a8)
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$hx,r)},
kN(a,b,c){var s=0,r=A.x(t.p),q,p,o,n,m,l
var $async$kN=A.y(function(d,e){if(d===1)return A.u(e,r)
for(;;)switch(s){case 0:s=3
return A.j(a.af("assets/dynamic.rsb.smf",268435456),$async$kN)
case 3:o=e
n=A.v2(o).e
m=A.M(n)
l=new A.aC(n,m.h("m(1)").a(new A.kO()),m.h("aC<1,m>")).jO(0)
for(n=new A.bE(b,b.r,b.e,A.q(b).h("bE<1>"));n.u();){m=n.d
p=B.b.gby(A.bw(m,"\\","/").split("/")).toUpperCase()
if(!l.G(0,p))throw A.b(A.b1("missingLevelSlot",p,null))}q=A.vb(o,b,new A.kP(c))
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$kN,r)},
op(a,b){var s,r,q,p,o,n,m=b.length
if(m===0)return!1
for(s=a.length,r=0;r<s;){if(0>=m)return A.a(b,0)
q=B.d.cr(a,b[0],r)
if(q<0||q+m>s)return!1
o=1
for(;;){if(!(o<m)){p=!0
break}n=q+o
if(!(n>=0&&n<s))return A.a(a,n)
if(a[n]!==b[o]){p=!1
break}++o}if(p)return!0
r=q+1}return!1},
eH(a,b,c){var s=0,r=A.x(t.y),q,p,o,n,m,l,k,j
var $async$eH=A.y(function(d,e){if(d===1)return A.u(e,r)
for(;;)switch(s){case 0:if(c.length===0){q=!1
s=1
break}p=a.c,o=p.length,n=0
case 3:if(!(n<o)){s=5
break}m=p[n].a
s=B.e.ac(m.toUpperCase(),"META-INF/")&&B.e.b7(m.toUpperCase(),".RSA")?6:7
break
case 6:j=A
s=8
return A.j(a.af(m,4194304),$async$eH)
case 8:if(j.op(e,c)){q=!0
s=1
break}case 7:case 4:++n
s=3
break
case 5:s=9
return A.j(A.ci(b),$async$eH)
case 9:l=e
p=l.a
o=l.f
k=p-o
if(k<=0||k>4194304){q=!1
s=1
break}j=A
s=10
return A.j(A.aH(b,o,k),$async$eH)
case 10:q=j.op(e,c)
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$eH,r)},
kF(a0,a1){var s=0,r=A.x(t.N),q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a
var $async$kF=A.y(function(a2,a3){if(a2===1)return A.u(a3,r)
for(;;)A:switch(s){case 0:b=A.aJ("^classes(\\d*)\\.dex$",!0)
a=A.i([],t.Y)
for(p=a0.c,o=p.length,n=0,m=0;m<o;++m){l=p[m]
k=l.a
j=b.cq(k)
if(j==null)continue
i=j.b
if(1>=i.length){q=A.a(i,1)
s=1
break A}h=i[1]
g=h.length===0?1:A.lX(h,null)
i=!0
if(g!=null)if(!(g<1))k=k!==(g===1?"classes.dex":"classes"+A.G(g)+".dex")
else k=i
else k=i
if(k)throw A.b(B.Q)
B.b.k(a,l)
if(g>n)n=g}p=a.length
if(p===0||n!==p)throw A.b(B.Q)
f=null,m=0
case 3:if(!(m<a.length)){s=5
break}l=a[m]
o=a1.$0()
if(o==null?!1:o)A.d(B.k)
e=l.a
s=6
return A.j(a0.af(e,33554432),$async$kF)
case 6:d=a3
c=A.rW(d)
if(c>0){if(f!=null||c!==1||A.k(d,0,null).getUint32(96,!0)!==1)throw A.b(B.Q)
f=e}case 4:a.length===p||(0,A.W)(a),++m
s=3
break
case 5:q=f==null?"classes"+(n+1)+".dex":f
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$kF,r)},
rW(a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=a2.length
if(a1<112||B.a3.fq(B.d.aP(a2,0,4),!0)!=="dex\n")throw A.b(B.y)
s=new A.kE(A.k(a2,0,null))
r=s.$1(56)
q=s.$1(60)
p=s.$1(64)
o=s.$1(68)
n=s.$1(96)
m=s.$1(100)
if(q+r*4>a1||o+p*4>a1||m+n*32>a1)throw A.b(B.y)
l=B.F.I("Lcom/talkweb/securitypay/HookApplication;")
k=t.S
j=A.aS(k)
for(i=l.length,h=0;h<r;++h){g=s.$1(q+h*4)
if(g>=a1)throw A.b(B.y)
f=0
for(;;){if(g<a1){e=g+1
if(!(g>=0))return A.a(a2,g)
d=(a2[g]&128)!==0
g=e}else d=!1
if(!d)break;++f
if(f>4)throw A.b(B.y)}d=g+i
if(d<a1){if(!(d>=0&&d<a1))return A.a(a2,d)
d=a2[d]!==0}else d=!0
if(d)continue
b=0
for(;;){if(!(b<i)){c=!0
break}d=g+b
if(!(d>=0&&d<a1))return A.a(a2,d)
if(a2[d]!==l[b]){c=!1
break}++b}if(c)j.k(0,h)}a=A.aS(k)
for(h=0;h<p;++h)if(j.G(0,s.$1(o+h*4)))a.k(0,h)
for(a0=0,h=0;h<n;++h)if(a.G(0,s.$1(m+h*32)))++a0
return a0},
hM:function hM(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
eS:function eS(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
lb:function lb(a,b){this.a=a
this.b=b},
l8:function l8(a){this.a=a},
l9:function l9(a){this.a=a},
la:function la(a){this.a=a},
l3:function l3(){},
l4:function l4(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
ha:function ha(a,b){this.a=a
this.b=b},
kO:function kO(){},
kP:function kP(a){this.a=a},
kE:function kE(a){this.a=a},
v1(a,b){var s,r,q,p,o,n,m,l,k,j,i
try{s=A.me(a)
s.dV()
r="L"+A.bw(b,".","/")+";"
q=null
p=0
for(;;){m=p
l=s
k=!1
k=l.a.length
k=96<=k&&4<=k-96
if(!k)A.d(B.c)
l=l.b.getUint32(96,!0)
if(typeof m!=="number")return m.aH()
if(!(m<l))break
m=s
l=!1
l=m.a.length
l=100<=l&&4<=l-100
if(!l)A.d(B.c)
m=m.b.getUint32(100,!0)
l=p
if(typeof l!=="number")return l.U()
o=m+l*32
m=s
l=s
k=A.A(o)
j=!1
if(k>=0){j=l.a.length
j=k<=j&&4<=j-k}if(!j)A.d(B.c)
l=l.b.getUint32(k,!0)
k=!1
k=m.a.length
k=64<=k&&4<=k-64
if(!k)A.d(B.c)
k=m.b
if(l>=k.getUint32(64,!0))A.d(B.l)
j=!1
j=m.a.length
j=68<=j&&4<=j-68
if(!j)A.d(B.c)
l=k.getUint32(68,!0)+l*4
j=!1
j=m.a.length
j=l<=j&&4<=j-l
if(!j)A.d(B.c)
if(m.W(k.getUint32(l,!0))===r)q=o
m=p
if(typeof m!=="number")return m.v()
p=m+1}if(q==null)return null
m=A.t9(s,q,b,r)
return m}catch(i){m=A.a3(i)
if(m instanceof A.h){n=m
throw A.b(A.b1("invalidApk","Invalid DEX: "+n.a,null))}else throw i}},
t9(b8,b9,c0,c1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4="Landroidx/multidex/MultiDex;->install(Landroid/content/Context;)V",b5={},b6=b8.p(b9+8),b7=b6===4294967295?null:b8.b5(b6)
if(b7!=null&&B.e.ac(b7,"L")&&B.e.b7(b7,";")){s=B.e.a7(b7,1,b7.length-1)
r=A.bw(s,"/",".")}else r=null
b5.a=!1
q=new A.kG(b5,c0,r)
s=t.S
if(!A.ct([1,17],s).G(0,b8.p(b9+4)))return q.$1("Application wrapper must be a concrete public class")
if(r==null||b7===c1)return q.$1("Application wrapper has no usable direct superclass")
p=b8.p(b9+12)
if(p!==0){b8.b0(p,4)
o=b8.p(p)
if(B.a.A(p,4)!==0||o>B.a.q(b8.a.length-p-4,2))throw A.b(B.af)
for(n=b8.b,m=p+4,l=b8.a.length,k=64<=l,j=4<=l-64,i=68<=l,h=4<=l-68,g=0;g<o;++g){f=m+g*2
if(!(f<=l&&2<=l-f))A.d(B.c)
f=n.getUint16(f,!0)
if(!(k&&j))A.d(B.c)
if(f>=n.getUint32(64,!0))A.d(B.l)
if(!(i&&h))A.d(B.c)
f=n.getUint32(68,!0)+f*4
if(!(f<=l&&4<=l-f))A.d(B.c)
b8.W(n.getUint32(f,!0))}if(o!==0)return q.$1("Application wrapper declares interfaces")}if(b8.p(b9+28)!==0)return q.$1("Application wrapper declares static values")
e=b8.p(b9+24)
if(e===0)return q.$1("Application wrapper has no public constructor")
n=t.t
d=A.i([],n)
for(g=0;g<4;++g){c=b8.a6(e)
B.b.k(d,c.a)
e=c.b}m=d.length
if(0>=m)return A.a(d,0)
if(d[0]===0){if(1>=m)return A.a(d,1)
m=d[1]!==0}else m=!0
if(m)return q.$1("Application wrapper declares fields")
b=A.aS(t.N)
for(m=b8.f,l=m.length,k=c1.length+2,j=c1+"->",i=b8.b,h=b8.a.length,f=A.G(b7)+"->",a=0,a0=0;a0<m.length;m.length===l||(0,A.W)(m),++a0){a1=m[a0]
a2=b8.aC(a1.a)
if(!B.e.ac(a2,j))continue
a3=B.e.bB(a2,k)
if(!b.k(0,a3))return q.$1("Application wrapper has duplicate method signatures")
a4=a3==="<init>()V"
a5=a3==="attachBaseContext(Landroid/content/Context;)V"
a6=B.eu.t(0,a3)
a7=!0
if(!(!a4&&!a5&&a6==null))if(a1.d===a4)if(a4)a7=a1.b!==65537
else{a7=a1.b
a7=a5?!A.ct([1,4],s).G(0,a7):a7!==1}if(a7)return q.$1("Application wrapper declares an unsupported method")
if(a4)++a
if(a4)a8=1
else if(a5)a8=2
else{a6.toString
a8=a6}a9=a1.c
a7=!0
if(a9!==0){if(!(a9<=h&&2<=h-a9))A.d(B.c)
if(i.getUint16(a9,!0)===a8){b0=a9+2
if(!(b0<=h&&2<=h-b0))A.d(B.c)
if(i.getUint16(b0,!0)===a8){b0=a9+4
if(!(b0<=h&&2<=h-b0))A.d(B.c)
if(i.getUint16(b0,!0)===a8){a7=a9+6
if(!(a7<=h&&2<=h-a7))A.d(B.c)
a7=i.getUint16(a7,!0)!==0}}}}if(a7)return q.$1("Application wrapper method has unsupported code metadata")
b1=A.kI(b8,a1)
a7=!0
if(b1!=null){b0=b1.length
if(b0!==2)b0=!(a5&&b0===3)
else b0=!1
if(!b0)if(B.b.gby(b1).c.length===1)if(B.b.gak(B.b.gby(b1).c)===14){a7=B.b.gaS(b1)
b0=a4?112:111
b2=A.i(new Array(a8),n)
for(g=0;g<a8;++g)b2[g]=g
a7=!A.ml(b8,a7,b0,f+a3,b2)}}if(a7)return q.$1("Application wrapper does more than forward to its superclass")
a7=b1.length
if(a7===3){if(1>=a7)return A.a(b1,1)
b3=b1[1]
if(!A.ml(b8,b3,113,b4,B.dc)&&!A.ml(b8,b3,113,b4,B.de))return q.$1("Application wrapper has an unsupported MultiDex call")
b5.a=!0}}if(a!==1)return q.$1("Application wrapper must have one public no-argument constructor")
return q.$0()},
ml(a,b,c,d,e){var s,r,q,p,o,n,m=b.c,l=!0
if(!b.d){s=m.length
if(s===3){if(1>=s)return A.a(m,1)
l=a.aC(m[1])!==d}}if(l)return!1
l=b.b
if(l===c){for(l=e.length,r=0,q=0;q<l;++q)r=(r|B.a.B(e[q],q*4))>>>0
s=m.length
if(0>=s)return A.a(m,0)
if(m[0]===(c|l<<12)>>>0){if(2>=s)return A.a(m,2)
l=m[2]===r}else l=!1
return l}s=c+6
p=!0
if(l===s){l=m.length
if(0>=l)return A.a(m,0)
if(m[0]===(s|e.length<<8)>>>0){if(2>=l)return A.a(m,2)
l=m[2]!==B.b.gaS(e)}else l=p}else l=p
if(l)return!1
o=e.length
n=J.cX(o,t.y)
for(q=0;q<o;++q){if(!(q<e.length))return A.a(e,q)
n[q]=e[q]===B.b.gaS(e)+q}return B.b.ck(n,new A.kv())},
uY(c3,c4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2
try{s=A.me(c3)
s.dV()
r=A.aS(t.N)
for(b2=A.rc(c4,c4.r,A.q(c4).c),b3=b2.$ti.c;b2.u();){b4=b2.d
q=b4==null?b3.a(b4):b4
J.pF(r,"L"+A.bw(q,".","/")+";")}p=r
if(p.a===0)return!1
o=new A.lh(p)
n=0
for(;;){r=n
b2=s
b3=!1
b3=b2.a.length
b3=96<=b3&&4<=b3-96
if(!b3)A.d(B.c)
b2=b2.b.getUint32(96,!0)
if(typeof r!=="number")return r.aH()
if(!(r<b2))break
A:{r=s
b2=!1
b2=r.a.length
b2=100<=b2&&4<=b2-100
if(!b2)A.d(B.c)
r=r.b.getUint32(100,!0)
b2=n
if(typeof b2!=="number")return b2.U()
m=r+b2*32
r=s
b2=s
b3=A.A(m)
b4=!1
if(b3>=0){b4=b2.a.length
b4=b3<=b4&&4<=b4-b3}if(!b4)A.d(B.c)
b2=b2.b.getUint32(b3,!0)
b3=!1
b3=r.a.length
b3=64<=b3&&4<=b3-64
if(!b3)A.d(B.c)
b3=r.b
if(b2>=b3.getUint32(64,!0))A.d(B.l)
b4=!1
b4=r.a.length
b4=68<=b4&&4<=b4-68
if(!b4)A.d(B.c)
b2=b3.getUint32(68,!0)+b2*4
b4=!1
b4=r.a.length
b4=b2<=b4&&4<=b4-b2
if(!b4)A.d(B.c)
if(J.lD(p,r.W(b3.getUint32(b2,!0))))break A
r=s
b2=m
if(typeof b2!=="number")return b2.v()
b2+=8
b3=!1
if(b2>=0){b3=r.a.length
b3=b2<=b3&&4<=b3-b2}if(!b3)A.d(B.c)
l=r.b.getUint32(b2,!0)
if(!J.L(l,4294967295)){r=s
b2=A.A(l)
b3=!1
b3=r.a.length
b3=64<=b3&&4<=b3-64
if(!b3)A.d(B.c)
b3=r.b
if(b2>=b3.getUint32(64,!0))A.d(B.l)
b4=!1
b4=r.a.length
b4=68<=b4&&4<=b4-68
if(!b4)A.d(B.c)
b2=b3.getUint32(68,!0)+b2*4
b4=!1
if(b2>=0){b4=r.a.length
b4=b2<=b4&&4<=b4-b2}if(!b4)A.d(B.c)
r=o.$1(r.W(b3.getUint32(b2,!0)))}else r=!1
if(r)return!0
r=s
b2=m
if(typeof b2!=="number")return b2.v()
b2+=12
b3=!1
if(b2>=0){b3=r.a.length
b3=b2<=b3&&4<=b3-b2}if(!b3)A.d(B.c)
k=r.b.getUint32(b2,!0)
if(!J.L(k,0)){r=s
b2=A.A(k)
b3=r.c
b3===$&&A.e()
if(b2<b3)A.d(B.v)
b3=!1
if(b2>=0){r=r.a.length
r=b2<=r&&4<=r-b2}else r=b3
if(!r)A.d(B.c)
r=s
b2=A.A(k)
b3=!1
if(b2>=0){b3=r.a.length
b3=b2<=b3&&4<=b3-b2}if(!b3)A.d(B.c)
j=r.b.getUint32(b2,!0)
r=k
if(typeof r!=="number")return r.A()
if(B.w.A(r,4)===0){r=j
b2=s.a
b3=k
if(typeof b3!=="number")return A.b_(b3)
b3=B.w.q(b2.length-b3-4,2)
if(typeof r!=="number")return r.bg()
b3=r>b3
r=b3}else r=!0
if(r)throw A.b(B.af)
i=0
for(;;){r=i
b2=j
if(typeof r!=="number")return r.aH()
if(typeof b2!=="number")return A.b_(b2)
if(!(r<b2))break
r=s
b2=s
b3=k
if(typeof b3!=="number")return b3.v()
b4=i
if(typeof b4!=="number")return b4.U()
b4=b3+4+b4*2
b3=!1
if(b4>=0){b3=b2.a.length
b3=b4<=b3&&2<=b3-b4}if(!b3)A.d(B.c)
b2=b2.b.getUint16(b4,!0)
b3=!1
b3=r.a.length
b3=64<=b3&&4<=b3-64
if(!b3)A.d(B.c)
b3=r.b
if(b2>=b3.getUint32(64,!0))A.d(B.l)
b4=!1
b4=r.a.length
b4=68<=b4&&4<=b4-68
if(!b4)A.d(B.c)
b2=b3.getUint32(68,!0)+b2*4
b4=!1
b4=r.a.length
b4=b2<=b4&&4<=b4-b2
if(!b4)A.d(B.c)
if(o.$1(r.W(b3.getUint32(b2,!0))))return!0
r=i
if(typeof r!=="number")return r.v()
i=r+1}}}r=n
if(typeof r!=="number")return r.v()
n=r+1}h=0
for(;;){r=h
b2=s
b3=!1
b3=b2.a.length
b3=88<=b3&&4<=b3-88
if(!b3)A.d(B.c)
b2=b2.b.getUint32(88,!0)
if(typeof r!=="number")return r.aH()
if(!(r<b2))break
r=s
b2=!1
b2=r.a.length
b2=92<=b2&&4<=b2-92
if(!b2)A.d(B.c)
r=r.b.getUint32(92,!0)
b2=h
if(typeof b2!=="number")return b2.U()
g=r+b2*8
r=s
b2=s
b3=A.A(g)
b4=!1
if(b3>=0){b4=b2.a.length
b4=b3<=b4&&2<=b4-b3}if(!b4)A.d(B.c)
b2=b2.b.getUint16(b3,!0)
b3=!1
b3=r.a.length
b3=64<=b3&&4<=b3-64
if(!b3)A.d(B.c)
b3=r.b
if(b2>=b3.getUint32(64,!0))A.d(B.l)
b4=!1
b4=r.a.length
b4=68<=b4&&4<=b4-68
if(!b4)A.d(B.c)
b2=b3.getUint32(68,!0)+b2*4
b4=!1
b4=r.a.length
b4=b2<=b4&&4<=b4-b2
if(!b4)A.d(B.c)
if(!J.lD(p,r.W(b3.getUint32(b2,!0)))&&o.$1(s.aC(h)))return!0
r=h
if(typeof r!=="number")return r.v()
h=r+1}f=0
for(;;){r=f
b2=s
b3=!1
b3=b2.a.length
b3=80<=b3&&4<=b3-80
if(!b3)A.d(B.c)
b2=b2.b.getUint32(80,!0)
if(typeof r!=="number")return r.aH()
if(!(r<b2))break
if(o.$1(s.bM(f)))return!0
r=f
if(typeof r!=="number")return r.v()
f=r+1}e=s.p(52)
d=s.p(e)
c=0
for(;;){r=c
b2=d
if(typeof r!=="number")return r.aH()
if(typeof b2!=="number")return A.b_(b2)
if(!(r<b2))break
B:{r=e
if(typeof r!=="number")return r.v()
b2=c
if(typeof b2!=="number")return b2.U()
b=r+4+b2*12
r=s
b2=A.A(b)
b3=!1
if(b2>=0){b3=r.a.length
b3=b2<=b3&&2<=b3-b2}if(!b3)A.d(B.c)
if(r.b.getUint16(b2,!0)!==8)break B
r=s
b2=b
if(typeof b2!=="number")return b2.v()
b2+=4
b3=!1
if(b2>=0){b3=r.a.length
b3=b2<=b3&&4<=b3-b2}if(!b3)A.d(B.c)
a=r.b.getUint32(b2,!0)
r=s
b2=b
if(typeof b2!=="number")return b2.v()
b2+=8
b3=!1
if(b2>=0){b3=r.a.length
b3=b2<=b3&&4<=b3-b2}if(!b3)A.d(B.c)
a0=r.b.getUint32(b2,!0)
r=s
b2=a
if(typeof b2!=="number")return b2.U()
b2*=8
b3=A.A(a0)
b4=r.c
b4===$&&A.e()
if(b3<b4)A.d(B.v)
b4=!1
if(b3>=0)if(b2>=0){r=r.a.length
r=b3<=r&&b2<=r-b3}else r=b4
else r=b4
if(!r)A.d(B.c)
r=a0
if(typeof r!=="number")return r.A()
if(B.w.A(r,4)!==0)throw A.b(B.ac)
a1=0
for(;;){r=a1
b2=a
if(typeof r!=="number")return r.aH()
if(typeof b2!=="number")return A.b_(b2)
if(!(r<b2))break
r=a0
b2=a1
if(typeof b2!=="number")return b2.U()
if(typeof r!=="number")return r.v()
a2=r+b2*8
b2=s
r=A.A(a2)
b3=!1
if(r>=0){b3=b2.a.length
b3=r<=b3&&2<=b3-r}if(!b3)A.d(B.c)
a3=b2.b.getUint16(r,!0)
r=a3
if(typeof r!=="number")return r.bg()
b2=!0
if(!(r>8)){r=s
b3=a2
if(typeof b3!=="number")return b3.v()
b3+=2
b4=!1
if(b3>=0){b4=r.a.length
b4=b3<=b4&&2<=b4-b3}if(!b4)A.d(B.c)
if(r.b.getUint16(b3,!0)===0){r=s
b2=a2
if(typeof b2!=="number")return b2.v()
b2+=6
b3=!1
if(b2>=0){b3=r.a.length
b3=b2<=b3&&2<=b3-b2}if(!b3)A.d(B.c)
r=r.b.getUint16(b2,!0)!==0}else r=b2}else r=b2
if(r)throw A.b(B.ae)
r=s
b2=a2
if(typeof b2!=="number")return b2.v()
b2+=4
b3=!1
if(b2>=0){b3=r.a.length
b3=b2<=b3&&2<=b3-b2}if(!b3)A.d(B.c)
a4=r.b.getUint16(b2,!0)
r=a3
if(typeof r!=="number")return r.aG()
r=r>=4?s.aC(a4):s.bM(a4)
if(o.$1(r))return!0
r=a1
if(typeof r!=="number")return r.v()
a1=r+1}}r=c
if(typeof r!=="number")return r.v()
c=r+1}for(r=s.f,b2=r.length,b3=t.S,b5=0;b5<r.length;r.length===b2||(0,A.W)(r),++b5){a5=r[b5]
b4=s
b6=!1
b6=b4.a.length
b6=92<=b6&&4<=b6-92
if(!b6)A.d(B.c)
a6=b4.b.getUint32(92,!0)+a5.a*8
b4=s
b6=s
b7=A.A(a6)
b8=!1
if(b7>=0){b8=b6.a.length
b8=b7<=b8&&2<=b8-b7}if(!b8)A.d(B.c)
b6=b6.b.getUint16(b7,!0)
b7=!1
b7=b4.a.length
b7=64<=b7&&4<=b7-64
if(!b7)A.d(B.c)
b7=b4.b
if(b6>=b7.getUint32(64,!0))A.d(B.l)
b8=!1
b8=b4.a.length
b8=68<=b8&&4<=b8-68
if(!b8)A.d(B.c)
b6=b7.getUint32(68,!0)+b6*4
b8=!1
b8=b4.a.length
b8=b6<=b8&&4<=b8-b6
if(!b8)A.d(B.c)
if(J.lD(p,b4.W(b7.getUint32(b6,!0)))||a5.c===0)continue
a7=A.kI(s,a5)
if(a7==null)return!0
for(b4=a7,b6=b4.length,b9=0;b9<b4.length;b4.length===b6||(0,A.W)(b4),++b9){a8=b4[b9]
if(a8.d)continue
a9=a8.b
b0=a8.c
if(A.ct([28,31,32,34,35,36,37],b3).G(0,a9)){b7=s
b8=J.b0(b0,1)
c0=!1
c0=b7.a.length
c0=64<=c0&&4<=c0-64
if(!c0)A.d(B.c)
c0=b7.b
if(b8>=c0.getUint32(64,!0))A.d(B.l)
c1=!1
c1=b7.a.length
c1=68<=c1&&4<=c1-68
if(!c1)A.d(B.c)
b8=c0.getUint32(68,!0)+b8*4
c1=!1
c1=b7.a.length
c1=b8<=c1&&4<=c1-b8
if(!c1)A.d(B.c)
b7=o.$1(b7.W(c0.getUint32(b8,!0)))}else b7=!1
if(b7)return!0
b7=a9
if(typeof b7!=="number")return b7.aG()
if(b7>=82){b7=a9
if(typeof b7!=="number")return b7.cG()
b7=b7<=109&&o.$1(s.bM(J.b0(b0,1)))}else b7=!1
if(b7)return!0
b7=a9
if(!(b7>=110&&b7<=114))b7=b7>=116&&b7<=120||b7===250||b7===251
else b7=!0
if(b7&&o.$1(s.aC(J.b0(b0,1))))return!0
if(J.L(a9,250)||J.L(a9,251)||J.L(a9,255)){b7=J.L(a9,255)?J.b0(b0,1):J.b0(b0,3)
b7=A.rC(s,b7,o)}else b7=!1
if(b7)return!0
if(J.L(a9,252)||J.L(a9,253))return!0}}return!1}catch(c2){r=A.a3(c2)
if(r instanceof A.h){b1=r
throw A.b(A.b1("invalidApk","Invalid DEX: "+b1.a,null))}else throw c2}},
rC(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h
if(b>=a.p(72))throw A.b(B.a9)
s=a.p(76)+b*12
if(c.$1(a.b5(a.p(s+4))))return!0
r=a.p(s+8)
if(r===0)return!1
a.b0(r,4)
q=a.p(r)
if(B.a.A(r,4)!==0||q>B.a.q(a.a.length-r-4,2))throw A.b(B.T)
for(p=a.b,o=r+4,n=a.a.length,m=64<=n,l=4<=n-64,k=68<=n,j=4<=n-68,i=0;i<q;++i){h=o+i*2
if(!(h<=n&&2<=n-h))A.d(B.c)
h=p.getUint16(h,!0)
if(!(m&&l))A.d(B.c)
if(h>=p.getUint32(64,!0))A.d(B.l)
if(!(k&&j))A.d(B.c)
h=p.getUint32(68,!0)+h*4
if(!(h<=n&&4<=n-h))A.d(B.c)
if(c.$1(a.W(p.getUint32(h,!0))))return!0}return!1},
mo(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
try{s=A.me(a)
r=s.dV()
q=A.bt(B.r.I(a).a)
p=J.a6(r)===1?J.pM(r):null
o=new A.kH(s)
n=p!=null&&o.$1(p)
m=p!=null&&A.tA(s,p,n)
k=J.a6(r)
j=m&&n
i=J.pH(r,o)
if(m)B.ev.t(0,q)
h=m?p:null
return new A.k8(new A.hN(q,k,m,j,i),h)}catch(g){k=A.a3(g)
if(k instanceof A.h){l=k
throw A.b(A.b1("invalidApk","Invalid DEX: "+l.a,null))}else throw g}},
tA(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=b.c
if(d===0||b.b!==2||!b.d||a.M(d)!==8||a.M(d+2)!==1||a.M(d+4)!==3||a.M(d+6)!==0||a.p(d+12)!==70)return!1
if(!A.kL(a,b,0,B.dZ,c))return!1
if(a.jr())return!1
s=A.am(t.N,t.c2)
for(r=a.r,q=r.length,p=0;p<r.length;r.length===q||(0,A.W)(r),++p){o=r[p]
n=a.aC(o.a)
if(n==="Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->LazyCreate(Landroid/os/Bundle;)V"||n==="Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->onCreate(Landroid/os/Bundle;)V"){if(s.ae(n))return!1
s.i(0,n,o)}}if(s.a!==2)return!1
r=t.S
m=A.am(r,r)
for(r=new A.bF(s,s.r,s.e,s.$ti.h("bF<2>"));r.u();){q=r.d
l=q.a
k=B.e.G(a.aC(l),"->LazyCreate(")
if(!A.tB(a,q,k))return!1
m.i(0,l,k?3:22)}for(r=a.f,q=r.length,j=0,p=0;p<r.length;r.length===q||(0,A.W)(r),++p){o=r[p]
if(o.c===0)continue
i=A.kI(a,o)
if(i==null)return!1
for(l=i.length,h=o.a,g=0;g<i.length;i.length===l||(0,A.W)(i),++g){f=i[g]
e=f.b
if(!(e>=110&&e<=114))e=e>=116&&e<=120||e===250||e===251
else e=!0
if(e){e=f.c
if(1>=e.length)return A.a(e,1)
e=a.aC(e[1])===u.k}else e=!1
if(e){if(m.t(0,h)!==f.a)return!1;++j}}}return j===2},
kL(a2,a3,a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=a3.c
for(s=a2.b,r=a2.a.length,q=64<=r,p=4<=r-64,o=68<=r,n=4<=r-68,m=a1+16,l=a1+12,k=l<=r,j=4<=r-l,i=a4,h=0;h<a5.length;++h){g=a5[h]
f=g.length
if(!(k&&j))A.d(B.c)
if(i+f>s.getUint32(l,!0))return!1
e=m+i*2
if(a6&&h===0){if(!(e<=r&&4<=r-e))A.d(B.c)
if(s.getUint32(e,!0)!==987154)return!1}else for(d=0;d<g.length;++d){f=e+d*2
if(!(f<=r&&2<=r-f))A.d(B.c)
c=s.getUint16(f,!0)
if(!(d<g.length))return A.a(g,d)
b=g[d]
if(A.cM(b)){if(c!==b)return!1}else{a=A.A(B.b.gaS(g))&255
if(a===26)a0=a2.W(c)
else if(a===34){if(!(q&&p))A.d(B.c)
if(c>=s.getUint32(64,!0))A.d(B.l)
if(!(o&&n))A.d(B.c)
f=s.getUint32(68,!0)+c*4
if(!(f<=r&&4<=r-f))A.d(B.c)
f=a2.W(s.getUint32(f,!0))
a0=f}else{f=a===99?a2.bM(c):a2.aC(c)
a0=f}if(a0!==b)return!1}}i+=g.length}return!0},
tB(a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=u.x,b="Ljava/lang/System;->load(Ljava/lang/String;)V",a="Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V",a0=a5.c,a1=a6?3:22,a2=a6?41:60,a3=!0
if(a0!==0)if(a5.b===1)if(!a5.d){s=a4.M(a0)
if(s===(a6?15:18))if(a4.M(a0+2)===2){s=a0+4
if(a4.M(s)>=2)if(a4.M(s)<=a4.M(a0))if(a4.p(a0+12)>a2){r=a6?13:16
q=a6?1:3
p=a6?4208:374
a3=t.f
s=q<<8
o=q<<4>>>0
a3=!A.kL(a4,a5,a1,A.i([A.i([p,u.k,r],a3),A.i([10],a3),A.i([57,29],a3),A.i([34,"Ljava/lang/StringBuilder;"],a3),A.i([4208,"Ljava/lang/StringBuilder;-><init>()V",0],a3),A.i([p,u.l,r],a3),A.i([(s|12)>>>0],a3),A.i([8302,c,o],a3),A.i([12],a3),A.i([(s|26)>>>0,"/libSrc.so"],a3),A.i([8302,c,o],a3),A.i([12],a3),A.i([4206,u.A,0],a3),A.i([12],a3),A.i([4209,b,0],a3),A.i([1576],a3),A.i([26,"Src"],a3),A.i([4209,a,0],a3)],t.Q),!1)}}}if(a3)return!1
if(a6&&!A.kL(a4,a5,0,B.ep,!1))return!1
if(!a6&&!A.kL(a4,a5,0,B.dC,!1))return!1
n=A.kI(a4,a5)
if(n==null)return!1
a3=A.aS(t.S)
for(s=n.length,m=0;m<n.length;n.length===s||(0,A.W)(n),++m){l=n[m]
if(!l.d)a3.k(0,l.a)}if(!a3.G(0,a1)||!a3.G(0,a2))return!1
for(s=n.length,o=a1+29,k=a1+35,m=0;m<n.length;n.length===s||(0,A.W)(n),++m){l=n[m]
j=l.b
if(!(j>=110&&j<=114))j=j>=116&&j<=120||j===250||j===251
else j=!0
if(j){j=l.c
if(1>=j.length)return A.a(j,1)
i=a4.aC(j[1])
if(!(i===b&&l.a!==o))j=i===a&&l.a!==k
else j=!0
if(j)return!1}h=A.rK(n,l)
if(h==null)return!1
for(j=h.length,g=l.a>=a2,f=0;f<h.length;h.length===j||(0,A.W)(h),++f){e=h[f]
if(a3.G(0,e))d=g&&e<a2
else d=!0
if(d)return!1}}return a4.fX(a5,a3,0,a2)},
kI(a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,c=a1.c,b=a0.p(c+12),a=A.i([],t.b8)
for(s=a0.b,r=a0.a.length,q=t.t,p=t.S,o=c+16,n=0;n<b;){m=o+n*2
if(!(m<=r&&2<=r-m))A.d(B.c)
l=s.getUint16(m,!0)
k=l&255
j=k===0&&l!==0
if(j){if((n&1)===1||n+2>b)return d
i=m+2
if(!(i<=r&&2<=r-i))A.d(B.c)
h=s.getUint16(i,!0)
if(l===256)g=4+h*2
else if(l===512)g=2+h*4
else if(l===768){if(n+4>b||!A.ct([1,2,4,8],p).G(0,h))return d
i=m+4
if(!(i<=r&&4<=r-i))A.d(B.c)
g=4+B.a.q(h*s.getUint32(i,!0)+1,2)}else return d}else if(k===24)g=5
else{i=k!==250
if(!i||k===251)g=4
else{f=!0
if(!A.ct([3,6,9,20,23,27,36,37,38,42,43,44,252,253],p).G(0,k))if(!(k>=110&&k<=114))i=k>=116&&k<=120||!i||k===251
else i=f
else i=f
if(i)g=3
else{i=!0
if(!A.ct([2,5,8,19,21,22,25,26,28,31,32,34,35,41,254,255],p).G(0,k))if(!(k>=45&&k<=61))if(!(k>=68&&k<=109))if(!(k>=144&&k<=175))i=k>=208&&k<=226
if(i)g=2
else{i=!0
if(k>18)if(!A.ct([29,30,33,39,40],p).G(0,k))if(!(k>=123&&k<=143))i=k>=176&&k<=207
if(!i)return d
g=1}}}}if(g>b-n)return d
i=A.i([],q)
for(e=0;e<g;++e){f=m+e*2
if(!(f<=r&&2<=r-f))A.d(B.c)
i.push(s.getUint16(f,!0))}B.b.k(a,new A.cD(n,k,i,j))
n+=g}return a},
oD(a,b){var s=a+b*65536
return s>=2147483648?s-4294967296:s},
rK(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(b.d)return B.X
s=b.b
r=b.c
q=b.a
if(s===40){if(0>=r.length)return A.a(r,0)
p=r[0]>>>8
return A.i([q+(p>=128?p-256:p)],t.t)}if(s!==41)o=s>=50&&s<=61
else o=!0
if(o){if(1>=r.length)return A.a(r,1)
o=r[1]
return A.i([q+(o>=32768?o-65536:o)],t.t)}if(s===42){o=r.length
if(1>=o)return A.a(r,1)
n=r[1]
if(2>=o)return A.a(r,2)
return A.i([q+A.oD(n,r[2])],t.t)}o=s===38
if(!o&&s!==43&&s!==44)return B.X
n=r.length
if(1>=n)return A.a(r,1)
m=r[1]
if(2>=n)return A.a(r,2)
n=A.M(a)
l=new A.ae(a,n.h("t(1)").a(new A.kA(q+A.oD(m,r[2]))),n.h("ae<1>"))
if(l.gj(0)!==1)return null
k=l.gak(0).c
n=k.length
if(0>=n)return A.a(k,0)
m=k[0]
if(o)j=768
else j=s===43?256:512
if(m!==j)return null
if(o)return B.X
if(1>=n)return A.a(k,1)
p=k[1]
i=s===43?4:2+p*2
o=A.i([],t.t)
for(h=0;h<p;++h){n=i+h*2
m=k.length
if(!(n<m))return A.a(k,n)
j=k[n];++n
if(!(n<m))return A.a(k,n)
g=j+k[n]*65536
o.push(q+(g>=2147483648?g-4294967296:g))}return o},
me(a){var s=t.S,r=t.N,q=t.gu,p=A.i([],q)
q=A.i([],q)
q=new A.jJ(a,A.k(a,0,null),A.am(s,r),A.am(s,r),p,q)
q.he(a)
return q},
of(a,b){var s,r,q,p,o,n
for(s=a.length,r=b,q=1,p=0;r<s;){o=r+5552
o=o<s?o:s
for(;r<o;r=n){n=r+1
if(!(r>=0))return A.a(a,r)
q+=a[r]
p+=q}q=B.a.A(q,65521)
p=B.a.A(p,65521)}return p*65536+q},
bU:function bU(a,b,c){this.b=a
this.c=b
this.e=c},
kG:function kG(a,b,c){this.a=a
this.b=b
this.c=c},
kv:function kv(){},
lh:function lh(a){this.a=a},
li:function li(a){this.a=a},
hN:function hN(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
k8:function k8(a,b){this.a=a
this.b=b},
kH:function kH(a){this.a=a},
cG:function cG(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
cD:function cD(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
kA:function kA(a){this.a=a},
jJ:function jJ(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=$
_.d=c
_.e=d
_.f=e
_.r=f},
jL:function jL(a,b){this.a=a
this.b=b},
jM:function jM(){},
jK:function jK(a,b){this.a=a
this.b=b},
jN:function jN(a,b){this.a=a
this.b=b},
jO:function jO(){},
jP:function jP(){},
eT(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8){return new A.dw(r,j,f,i,h,a2,d,q,n,a,a1,a5,b,m,k,l,g,a8,a7,p,e,a6,c,o,a0,a4,s,a3)},
pS(a8){var s,r,q,p,o,n,m,l,k,j,i=new A.hL(a8),h=new A.hJ(a8),g=new A.hK(a8),f=i.$1("stage"),e=i.$1("operation"),d=i.$1("errorType"),c=i.$1("message"),b=i.$1("location"),a=i.$1("storageSample"),a0=h.$1("bytesWritten"),a1=h.$1("requiredBytes"),a2=h.$1("previousAvailableBytes"),a3=h.$1("availableBytes"),a4=h.$1("storageQuotaBytes"),a5=h.$1("storageUsageBytes"),a6=i.$1("browser"),a7=i.$1("platform")
i=i.$1("outputMode")
s=g.$1("persistentStorage")
g=g.$1("likelyStaticQuota")
r=h.$1("writeOffset")
q=h.$1("writeChunkSize")
p=h.$1("requestedEndOffset")
o=h.$1("currentOutputFileSize")
n=h.$1("truncateLength")
m=h.$1("browserRemainingQuotaBytes")
l=h.$1("previousBrowserRemainingQuotaBytes")
k=h.$1("storageQuotaBeforeCleanupBytes")
j=h.$1("storageUsageBeforeCleanupBytes")
return A.eT(a3,a6,m,a0,o,d,g,b,c,e,i,s,a7,a2,l,p,a1,f,h.$1("storageQuotaAfterCleanupBytes"),k,a4,a,h.$1("storageUsageAfterCleanupBytes"),j,a5,n,q,r)},
lu(a){var s,r
if(a==null||B.e.fP(a).length===0)return null
s=B.e.fP(a)
r=A.aJ('-----BEGIN|private[\\s_ -]*key|privateExponent|prime1|prime2|signingBackup|"(?:d|p|q|dp|dq|qi)"\\s*:',!1)
if(r.b.test(s)||B.e.ac(s,"{")||B.e.ac(s,"["))return"[redacted sensitive data]"
r=A.aJ("[A-Za-z0-9+/=_-]{80,}",!0)
s=A.bw(s,r,"[redacted data]")
r=A.aJ("[\\x00-\\x08\\x0b\\x0c\\x0e-\\x1f\\x7f]",!0)
s=A.bw(s,r,"")
return s.length<=1024?s:B.e.a7(s,0,1024)+"\u2026"},
dw:function dw(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p
_.ch=q
_.CW=r
_.cx=s
_.cy=a0
_.db=a1
_.dx=a2
_.dy=a3
_.fr=a4
_.fx=a5
_.fy=a6
_.go=a7
_.id=a8},
hL:function hL(a){this.a=a},
hJ:function hJ(a){this.a=a},
hK:function hK(a){this.a=a},
an(a){var s=a.$0()
if(s==null?!1:s)throw A.b(B.k)},
aH(a,b,c){var s=0,r=A.x(t.p),q,p
var $async$aH=A.y(function(d,e){if(d===1)return A.u(e,r)
for(;;)switch(s){case 0:if(b<0||c<0)throw A.b(B.bX)
s=3
return A.j(a.ab(b,c),$async$aH)
case 3:p=e
if(p.length!==c)throw A.b(B.ba)
q=p
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$aH,r)},
eR:function eR(){},
hO:function hO(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.e=!1},
hP:function hP(a,b,c){this.a=a
this.b=b
this.c=c},
lF(a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3=A.k(a5,0,null),a4=a5.length
if(a4<8||a3.getUint16(0,!0)!==3||a3.getUint16(2,!0)!==8||a3.getUint32(4,!0)!==a4)throw A.b(B.cN)
s=A.i([],t.bS)
for(r=t.gS,q=-1,p=0,o=null,n=8;n<a4;){if(n+8>a4)throw A.b(B.bZ)
m=a3.getUint16(n,!0)
l=a3.getUint16(n+2,!0)
k=a3.getUint32(n+4,!0)
if(l<8||k<l||n+k>a4)throw A.b(B.bm)
if(m===1){if(q>=0)throw A.b(B.bu)
o=A.pT(A.E(a5,n,n+k))
p=k
q=n}else if(m===258){if(o==null||k<36)throw A.b(B.cW)
j=a3.getUint32(n+20,!0)
i=o.length
if(j>=i)A.d(B.S)
if(!(j<i))return A.a(o,j)
h=o[j]
g=a3.getUint16(n+24,!0)
f=a3.getUint16(n+26,!0)
e=a3.getUint16(n+28,!0)
if(f<20||16+g+f*e>k)throw A.b(B.br)
d=A.i([],r)
for(j=n+16+g,c=0;c<e;++c){b=j+f*c
a=a3.getUint32(b+4,!0)
if(a>=i)A.d(B.S)
if(!(a<i))return A.a(o,a)
a0=o[a]
a=b+15
if(!(a>=0&&a<a4))return A.a(a5,a)
a1=a5[a]
a2=a3.getUint32(b+16,!0)
if(a1===3){if(a2>=i)A.d(B.S)
if(!(a2<i))return A.a(o,a2)
a=o[a2]}else a=a2
B.b.k(d,new A.ah(a0,a1,a2,a))}B.b.k(s,new A.ai(h,d))}n+=k}if(n!==a4||q<0||o==null)throw A.b(B.bw)
return new A.hQ(a5,q,p,o,s)},
pT(a){var s,r,q,p,o=A.k(a,0,null),n=a.length
if(n<28)throw A.b(B.ce)
s=o.getUint16(2,!0)
r=o.getUint32(8,!0)
q=o.getUint32(16,!0)
p=o.getUint32(20,!0)
if(s<28||s+r*4>n||p>n)throw A.b(B.cd)
return A.qi(r,new A.hR(p,o,s,a,(q&256)!==0),!1,t.N)},
n7(a,b,c){var s,r,q,p,o=b+(c?1:2)>a.length
if(o)throw A.b(B.co)
s=A.k(a,0,null)
if(c){if(!(b<a.length))return A.a(a,b)
r=a[b]}else r=s.getUint16(b,!0)
if((r&(c?128:32768))===0)return new A.a2(r,b+(c?1:2))
o=c?2:4
q=a.length
if(b+o>q)throw A.b(B.cz)
o=b+2
if(c){p=b+1
if(!(p<q))return A.a(a,p)
o=new A.a2((r&127)<<8|a[p],o)}else o=new A.a2((r&32767)<<16|s.getUint16(o,!0),b+4)
return o},
n8(a,b,c){var s,r,q
if(c){if(b>32767)throw A.b(B.bf)
if(b>=128)a.c9((B.a.n(b,8)|128)>>>0)
a.c9(b&255)}else{s=b<32768
r=s?2:4
q=new DataView(new ArrayBuffer(r))
if(s)q.setUint16(0,b,!0)
else{q.setUint16(0,(B.a.n(b,16)|32768)>>>0,!0)
q.setUint16(2,b&65535,!0)}a.k(0,J.hF(B.Y.gR(q)))}},
pU(a0,a1){var s,r,q,p,o,n,m,l,k,j=A.k(a0,0,null),i=j.getUint16(2,!0),h=j.getUint32(16,!0),g=j.getUint32(20,!0),f=j.getUint32(24,!0),e=(h&256)!==0,d=new Uint8Array(A.T(A.E(a0,0,g))),c=A.k(d,0,null),b=t.a,a=new A.cA(A.i([],b))
for(s=c.$flags|0,r=0;r<a1.length;++r){q=a.gj(0)
s&2&&A.c(c,11)
c.setUint32(i+r*4,q,!0)
if(!(r<a1.length))return A.a(a1,r)
p=a1[r]
q=p.length
A.n8(a,q,e)
if(e){o=B.o.I(p)
A.n8(a,o.length,!0)
a.k(0,o)
a.c9(0)}else{o=new DataView(new ArrayBuffer(q*2+2))
for(n=0;n<q;++n)o.setUint16(n*2,p.charCodeAt(n),!0)
a.k(0,J.hF(B.Y.gR(o)))}}while(B.a.A(a.gj(0),4)!==0)a.c9(0)
m=a.bP()
q=f===0
if(q)l=new Uint8Array(0)
else l=A.E(a0,f,null)
k=m.length
s&2&&A.c(c,11)
c.setUint32(4,d.length+k+l.length,!0)
c.setUint32(16,(h&4294967294)>>>0,!0)
c.setUint32(24,q?0:g+k,!0)
b=new A.cA(A.i([],b))
b.k(0,d)
b.k(0,m)
b.k(0,l)
return b.bP()},
hQ:function hQ(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
hT:function hT(){},
hU:function hU(){},
hV:function hV(){},
hS:function hS(a){this.a=a},
hW:function hW(a){this.a=a},
hR:function hR(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
ai:function ai(a,b){this.a=a
this.b=b},
ah:function ah(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
n9(a){return new A.dx("unsupportedApk",a,null)},
ce(a){var s,r,q,p=A.i([],t.t)
for(s=a.length,r=0;r<s;r=q){q=r+2
p.push(A.hB(B.e.a7(a,r,q),null,16))}return new Uint8Array(A.T(p))},
b6(a,b,c){var s,r,q,p
if(b<0||b+c.length>a.length)return!1
for(s=c.length,r=a.length,q=0;q<s;++q){p=b+q
if(!(p>=0&&p<r))return A.a(a,p)
if(a[p]!==c[q])return!1}return!0},
tE(a,b){var s,r,q,p,o,n
for(s=a.length,r=b.length,q=r===0,p=0,o=0;o<s;){if(q)A.d(A.bZ())
if(0>=r)return A.a(b,0)
o=B.d.cr(a,b[0],o)
if(o<0)return p
if(A.b6(a,o,b)){++p
n=p>1}else n=!1
if(n)return p;++o}return p},
oC(a,b){var s=B.a.m(1,b-1)
return(a&s)>>>0===0?a:a-s*2},
cP(a){return A.d(A.n9(a))},
r7(a){var s=new A.jV(a)
s.hg(a)
return s},
ox(a,b,c){return new A.cc(A.tR(a,b,c),t.bA)},
tR(a,b,c){return function(){var s=a,r=b,q=c
var p=0,o=2,n=[],m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6
return function $async$ox(a7,a8,a9){if(a8===1){n.push(a9)
p=o}for(;;)switch(p){case 0:a6=s.d
a6===$&&A.e()
p=a6?3:4
break
case 3:a6=s.b,m=r
case 5:if(!(l=m+4,l<=q)){p=7
break}s.a3(m,4)
k=a6.getUint32(m,!0)
j=k>>>24&159
i=j===16
if(!i&&j!==144){p=6
break}h=k&31
g=(k>>>5&524287)*4+(k>>>29&3)
g=(g&1048576)===0?g:g-2097152
f=s.ca(m)
f.toString
p=i?8:10
break
case 8:p=11
return a7.b=new A.cK(h,f+g,m),1
case 11:p=9
break
case 10:p=m+8<=q?12:13
break
case 12:s.a3(l,4)
e=a6.getUint32(l,!0)
p=e>>>22===580&&(e&31)===h&&(e>>>5&31)===h?14:15
break
case 14:p=16
return a7.b=new A.cK(h,f-B.a.A(f,4096)+g*4096+(e>>>10&4095),l),1
case 16:case 15:case 13:case 9:case 6:m=l
p=5
break
case 7:p=1
break
case 4:d=new A.kR()
a6=s.b,m=r
case 17:if(!(e=m+2,e<=q)){p=19
break}s.a3(m,2)
a0=a6.getUint16(m,!0)
l=m+d.$1(a0)
if(l>q){p=1
break}p=(a0&63488)===18432?20:21
break
case 20:h=a0>>>8&7
i=s.ca(m)
i.toString
a1=s.dP(B.a.q(i+4,4)*4+(a0&255)*4,4)
p=a1!=null&&a1>=r&&a1+4<=q?22:23
break
case 22:i=m+16
case 24:if(!(e+2<=q&&e<=i)){p=25
break}s.a3(e,2)
a2=a6.getUint16(e,!0)
a3=d.$1(a2)
a4=e+a3
if(a4>q){p=25
break}p=(a2&65280)===17408?26:28
break
case 26:a5=a2>>>3&15
p=(a2&7|a2>>>4&8)===h?29:30
break
case 29:p=a5===15?31:32
break
case 31:i=s.ca(e)
i.toString
s.a3(a1,4)
f=a6.getUint32(a1,!0)
f=(f&2147483648)>>>0===0?f:f-4294967296
p=33
return a7.b=new A.cK(h,i+4+f,e),1
case 33:case 32:p=25
break
case 30:p=27
break
case 28:f=a2&63488
if(!((f===18432||f===8192)&&(a2>>>8&7)!==h))if(!(a3===4&&(a2&65520)===63840&&(a2&15)!==h)){p=25
break}case 27:e=a4
p=24
break
case 25:case 23:case 21:case 18:m=l
p=17
break
case 19:case 1:return 0
case 2:return a7.c=n.at(-1),3}}}},
tT(a,b){var s,r=a.d
r===$&&A.e()
if(r){s=A.ce("610080522200805200013fd6880240f9e40300aa082d40f9e2830091e00314aae10313aa")
return a.cl(b,76)&&A.b6(a.a,b+32,s)&&(a.p(b+68)&4292870175)>>>0===1384120323&&a.p(b+72)===3594453248}return a.cl(b,46)&&A.b6(a.a,b+30,A.ce("2968ce6a04aa009028464946"))&&(a.M(b+42)&65280)===8960&&a.M(b+44)===18352},
tG(a,b,c,d,e){var s,r=a.d
r===$&&A.e()
if(r){if(e!==d+44||d+64>c)return!1
if(!A.b6(a.a,d+4,A.ce("88058052ff5f00392001c03d29e140f8e8030039e013803ce9f300f8080040f9080d40f9")))return!1
s=a.p(e-4)
if((a.p(e)>>>24&159)===16)r=s!==3573751839
else r=(s>>>24&159)!==144||(s&31)!==2
if(r)return!1
return a.p(e+4)===2432697313&&(a.p(e+8)&4292870175)>>>0===1384120323&&a.p(e+12)===706675684&&a.p(e+16)===3594453248}r=!1
if(d>=b+4)if(e===d+6)if(d+52<=c)if(a.M(d-4)===8974){r=a.a
r=A.b6(r,d+2,A.ce("61f9030a"))&&A.b6(r,d+8,A.ce("61f94f27014641f9030a002341f90f27212102912168837504901620d1f80cc0039002a900932046"))&&(a.M(d+48)&65280)===8960&&a.M(d+50)===18400}return r},
tz(c1,c2,c3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9=t.S,c0=A.aT(new A.fc("S2C_ICloud_LoginResult"),b9)
c0.push(0)
s=new Uint8Array(A.T(c0))
c0=c1.a
if(B.d.js(c0,B.d.gaS(s))<0)A.cP("Missing binding response type")
r=A.r7(c1)
q=A.aS(b9)
for(b9=[c2,c3],p=b9.length,o=c0.length,n=s.length,m=t.t,l=0;l<p;++l){k=b9[l]
for(j=k.length,i=j===0,h=0,g=0;h<o;h=f){if(i)A.d(A.bZ())
if(0>=j)return A.a(k,0)
h=B.d.cr(c0,k[0],h)
if(h<0)break
f=h+1
if(!A.b6(c0,h,k))continue;++g
if(g>16)A.cP("Ambiguous binding field contexts")
e=c1.d
e===$&&A.e()
if(B.a.A(h,e?4:2)!==0||!A.tT(c1,h))continue
d=c1.ca(h)
d.toString
c=r.j2(d)
b=r.fm(c)
a=e?76:46
if(b==null||h<b.a||h+a>b.b)continue
a0=r.bW(c)
a1=c-1
d=c-8
a2=b.a
a3=0
for(;;){if(!(a1>=0&&a1>=d))break
A:{a4=r.fm(a1)
if(a4==null||a2-a4.a>65536)break A
a5=A.i([],m)
a6=A.i([],m)
for(a7=a4.a,a8=a4.b,a9=A.ox(c1,a7,a8),b0=a9.$ti,a9=new A.cL(a9.a(),b0.h("cL<1>")),b0=b0.c;a9.u();){b1=a9.b
if(b1==null)b1=b0.a(b1)
b2=b1.b
b3=c1.dP(b2,n)
b4=b1.a
if(b4===(e?9:1)&&b3!=null&&A.b6(c0,b3,s))B.b.k(a5,b1.c)
if(b4===2)b2=b2===a0+(e?0:1)
else b2=!1
if(b2)B.b.k(a6,b1.c)}for(a9=a5.length,b5=0;b5<a5.length;a5.length===a9||(0,A.W)(a5),++b5){b6=a5[b5]
for(b0=a6.length,b7=0;b7<a6.length;a6.length===b0||(0,A.W)(a6),++b7){b8=a6[b7]
if(b8>b6&&b8-b6<=128&&A.tG(c1,a7,a8,b6,b8))++a3}}}--a1}if(a3===1)q.k(0,h)}}if(q.a!==1)A.cP("No unique type-scoped binding field registration")
return q.gak(0)},
vc(a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=t.ba,a1=A.i([],a0)
a0=A.i([],a0)
m=new A.jQ(a2,A.k(a2,0,null),a3,a1,a0)
m.hf(a2,a3)
s=m
r=A.bt(B.r.I(a2).a)
a0=a2.length
k=0
for(;;){if(!(k<4)){l=null
break}j=B.dn[k]
a1=!1
if(j.b===a3)if(j.c===a0)if(j.f===s.r)a1=j.d===r||j.e===r
if(a1){l=j
break}++k}a0=s.d
a0===$&&A.e()
q=A.ce(a0?"4aac8e520b0180522a0da072e8830039281540f9eb230039ea1302b8e00314aa":"47f26250c0f26900cdf811002868436908208df8040028460321012298472968")
a0=s.d
a0===$&&A.e()
i=A.ce(a0?"0a008052":"40f20000")
h=new Uint8Array(A.T(q))
a1=i.length
B.d.H(h,0,a1,i)
p=h
o=A.md()
g=A.md()
a0=l==null
f=!a0
if(f){o.scp(l.r)
g.scp(J.L(r,l.e))
e=g.aQ()?p:q
if(!s.cl(o.aQ(),e.length)||!A.b6(a2,o.aQ(),e)||A.tE(a2,e)!==1)A.cP("Unexpected native target: "+l.a+"/"+a3)}else{try{o.scp(A.tz(s,q,p))}catch(d){a0=A.a3(d)
if(a0 instanceof A.dx){n=a0
throw A.b(A.n9(A.G(n.b)+"; "+a3+", SHA256 "+A.G(r)))}else throw d}g.scp(A.b6(a2,o.aQ(),p))}c=new Uint8Array(A.T(a2))
b=o.aQ()
a=o.aQ()
if(typeof a!=="number")return a.v()
B.d.H(c,b,a+a1,i)
if(f){if(A.bt(B.r.I(c).a)!==l.e)A.cP("Native patch verification failed: "+l.a+"/"+a3)}else if(!A.b6(c,o.aQ(),p))A.cP("Native instruction verification failed: "+a3)
a1=a0?null:l.a
if(a1==null)a1="structural"
if(a0)J.pR(o.aQ(),16)
g.aQ()
return new A.hX(c,a1)},
hX:function hX(a,b){this.a=a
this.b=b},
dx:function dx(a,b,c){this.a=a
this.b=b
this.c=c},
cI:function cI(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
jQ:function jQ(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=$
_.e=d
_.f=e
_.r=""},
jR:function jR(){},
jS:function jS(a,b){this.a=a
this.b=b},
jV:function jV(a){var _=this
_.a=a
_.d=_.c=_.b=$},
jW:function jW(a){this.a=a},
kR:function kR(){},
eV(a,b){if(a<0||b<0||a>9007199254740991-b)throw A.b(B.cM)},
o5(a,b){return new A.dg(a,b.length,b,null,0)},
bj:function bj(a){var _=this
_.a=a
_.c=_.b=0
_.e=_.d=!1},
dg:function dg(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
v2(a){var s,r,q=A.o_(a)
A.k(a,4,8).getUint32(0,!0)
s=q.d
r=A.M(s)
return new A.hI(A.lS(new A.bH(new A.ae(s,r.h("t(1)").a(new A.lm()),r.h("ae<1>")),r.h("@(1)").a(new A.ln()),r.h("bH<1,@>")),t.N))},
vb(a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=null
a7.$2(0,"\u8bfb\u53d6 dynamic \u8d44\u6e90\u7d22\u5f15")
s=A.o_(a5)
r=t.v
q=A.am(t.N,r)
for(p=s.d,o=A.M(p),n=o.h("t(1)").a(new A.lr()),p=B.b.gE(p),o=new A.cy(p,n,o.h("cy<1>"));o.u();){n=p.gD()
q.i(0,n.a.toUpperCase(),n)}m=A.am(r,t.p)
for(r=new A.a8(a6,A.q(a6).h("a8<1,2>")).gE(0);r.u();){l=r.d
p=l.a
k=q.t(0,A.tv(p))
if(k==null)throw A.b(A.C("dynamic \u4e2d\u4e0d\u5b58\u5728\u5173\u5361\u69fd\u4f4d\uff1a"+p,a4,a4))
if(m.ae(k))throw A.b(A.C("\u91cd\u590d\u7684\u5173\u5361\u69fd\u4f4d\uff1a"+p,a4,a4))
o=l.b
if(o.length===0)throw A.b(A.C("\u5173\u5361 RTON \u5185\u5bb9\u4e3a\u7a7a\uff1a"+p,a4,a4))
m.i(0,k,o)}if(m.a===0){a7.$2(1,"\u65e0\u9700\u66ff\u6362\u5173\u5361")
return a5}a7.$2(0.1,"\u89e3\u538b Packages \u8d44\u6e90")
r=s.f
j=new Uint8Array(A.T(B.d.aP(s.c,0,r)))
i=A.tV(s,m,j)
if(i==null){a7.$2(1,"\u5173\u5361\u5185\u5bb9\u4e0e\u539f\u8d44\u6e90\u4e00\u81f4")
return a5}a7.$2(0.4,"\u538b\u7f29 Packages \u8d44\u6e90")
q=s.e
if(q===258)h=new A.iY(3,a4).jg(i,!0)
else if((q&2)!==0){t.L.a(i)
q=i.length
g=A.e7(B.G,q<32768?q+64:a4)
B.b7.jj(A.dQ(i,B.n,a4,a4),g,a4,!1,15)
h=g.b_()}else h=i
q=h.length
f=B.a.q(q+4095,4096)*4096
p=j.length
e=p+f
o=s.b
n=o.d
d=e-n
A.kQ(j,28,f)
c=i.length
A.kQ(j,32,c)
A.kQ(j,40,e)
a7.$2(0.85,"\u66f4\u65b0 RSB \u957f\u5ea6\u4e0e\u504f\u79fb")
b=a5.length+d
g=new Uint8Array(b)
a=o.c
B.d.H(g,0,a,a5)
p=a+p
B.d.H(g,a,p,j)
B.d.H(g,p,p+q,h)
B.d.F(g,a+e,b,a5,a+n)
for(q=s.a,p=q.length,n=e>4294967295,b=c>4294967295,a0=0;a0<q.length;q.length===p||(0,A.W)(q),++a0){a1=q[a0]
if(a1===o){a2=a1.b
a3=a2+132
if(n)A.d(B.B)
a3=A.k(g,a3,a3+4)
a3.$flags&2&&A.c(a3,11)
a3.setUint32(0,e,!0)
B.d.F(g,a2+140,a2+196,j,16)
a2+=160
if(b)A.d(B.B)
a2=A.k(g,a2,a2+4)
a2.$flags&2&&A.c(a2,11)
a2.setUint32(0,c,!0)}else{a2=a1.c
if(a2>a){a3=a1.b+128
a2+=d
if(a2<0||a2>4294967295)A.d(B.B)
a3=A.k(g,a3,a3+4)
a3.$flags&2&&A.c(a3,11)
a3.setUint32(0,a2,!0)}}}A.kQ(g,s.x+128,r+c)
a7.$2(1,"dynamic \u5173\u5361\u66ff\u6362\u5b8c\u6210")
return g},
tv(a){var s=A.bw(a,"\\","/").toUpperCase()
if(!B.e.G(s,"/"))return"PACKAGES/LEVELS/"+s
return s},
tV(a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=4096,a1={},a2=a4.f,a3=A.E(a4.c,a2,a2+a4.r)
a1.a=null
a2=a4.e
if(a2===258){s=A.uz(a3)
A.tW(a3,s,a3.length,"Zstandard \u5bf9\u9f50\u586b\u5145")
a2=a4.w
r=a1.a=new A.iU(134217728,null).dE(A.E(a3,0,s),a2,!0)
q=r
r=a2
a2=q}else{r=a4.w
if((a2&2)!==0){p=new A.iJ().dE(a3,r,!0)
a1.a=p
a2=p}else{p=A.E(a3,0,r)
a1.a=p
a2=p}}if(a2.length!==r)throw A.b(B.bq)
a2=A.q(a5).h("aR<1>")
r=a2.h("ae<l.E>")
o=A.aT(new A.ae(new A.aR(a5,a2),a2.h("t(l.E)").a(new A.kS(a1,a5)),r),r.h("l.E"))
B.b.bh(o,new A.kT())
a2=o.length
if(a2===0)return null
n=a1.a.length
for(m=0;r=o.length,m<r;o.length===a2||(0,A.W)(o),++m){l=o[m]
n+=B.a.q(a5.t(0,l).length+4095,a0)*4096-B.a.q(l.d+4095,a0)*4096}A.ol(n)
k=new Uint8Array(n)
for(j=0,i=0,m=0;m<o.length;o.length===r||(0,A.W)(o),++m){l=o[m]
a2=l.c
B.d.F(k,i,i+a2-j,a1.a,j)
i+=a2-j
h=a5.t(0,l)
g=h.length
B.d.H(k,i,i+g,h)
i+=B.a.q(g+4095,a0)*4096
j=a2+B.a.q(l.d+4095,a0)*4096}B.d.F(k,i,n,a1.a,j)
for(a2=a4.d,r=a2.length,m=0;m<a2.length;a2.length===r||(0,A.W)(a2),++m){l=a2[m]
g=l.c
f=0
e=0
for(;;){d=o.length
if(!(e<d&&o[e].c<g))break
c=e+1
if(!(e<d))return A.a(o,e)
b=o[e]
f+=B.a.q(a5.t(0,b).length+4095,a0)*4096-B.a.q(b.d+4095,a0)*4096
e=c}d=l.e
a=d+4
g+=f
if(g<0||g>4294967295)A.d(B.B)
a=A.k(a6,a,a+4)
a.$flags&2&&A.c(a,11)
a.setUint32(0,g,!0)
if(a5.ae(l)){g=d+8
d=a5.t(0,l).length
if(d>4294967295)A.d(B.B)
g=A.k(a6,g,g+4)
g.$flags&2&&A.c(g,11)
g.setUint32(0,d,!0)}}return k},
u6(a,b,c){var s,r,q,p,o=c.length
if(o!==b.d)return!1
for(s=b.c,r=a.length,q=0;q<o;++q){p=s+q
if(!(p<r))return A.a(a,p)
if(a[p]!==c[q])return!1}return!0},
o_(b2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=null,b1=4096
A.cN(b2,0,108,"RSB \u5934")
if(A.k(b2,0,4).getUint32(0,!0)!==1920164401)throw A.b(B.cn)
s=A.k(b2,4,8).getUint32(0,!0)
if(s!==3&&s!==4)throw A.b(A.C("\u4e0d\u652f\u6301 RSB \u7248\u672c "+s,b0,b0))
r=A.k(b2,40,44).getUint32(0,!0)
q=A.k(b2,44,48).getUint32(0,!0)
p=A.k(b2,48,52).getUint32(0,!0)
if(r===0||p<204)throw A.b(B.be)
o=r*p
A.cN(b2,q,o,"RSB RSG \u8868")
n=A.i([],t.gI)
for(m=b2.length,l=0;l<r;++l){k=q+l*p
j=k+128
i=A.k(b2,j,j+4).getUint32(0,!0)
j=k+132
h=A.k(b2,j,j+4).getUint32(0,!0)
j=i+h>m
if(j)A.d(A.C("RSG \u6570\u636e \u8d8a\u754c\u6216\u6587\u4ef6\u5df2\u622a\u65ad",b0,b0))
if(B.a.A(i,b1)!==0||B.a.A(h,b1)!==0||h<4096)throw A.b(B.bz)
B.b.k(n,new A.aX(A.ov(b2,k),k,i,h))}m=A.aT(n,t.x)
B.b.bh(m,new A.jE())
if(q+o>B.b.gaS(m).c)throw A.b(B.c2)
for(o=m.length,l=1;l<o;++l){j=m[l-1]
if(j.c+j.d>m[l].c)throw A.b(B.bg)}g=new A.ae(n,t.fp.a(new A.jF()),t.gY)
if(g.gj(0)!==1)throw A.b(B.bB)
f=g.gak(0)
o=f.c
e=A.E(b2,o,o+f.d)
if(A.k(e,0,4).getUint32(0,!0)===1920165744)o=A.k(e,4,8).getUint32(0,!0)!==3&&A.k(e,4,8).getUint32(0,!0)!==4
else o=!0
if(o)throw A.b(B.cr)
d=A.k(e,16,20).getUint32(0,!0)
if(d!==258)o=d>3
else o=!1
if(o)throw A.b(A.C("\u4e0d\u652f\u6301 Packages \u538b\u7f29\u6807\u5fd7 0x"+B.a.ah(d,16),b0,b0))
if(A.k(e,44,48).getUint32(0,!0)!==0||A.k(e,48,52).getUint32(0,!0)!==0)throw A.b(B.bc)
c=A.k(e,24,28).getUint32(0,!0)
b=A.k(e,28,32).getUint32(0,!0)
a=A.k(e,32,36).getUint32(0,!0)
A.cN(e,c,b,"Packages \u538b\u7f29\u6570\u636e")
o=!0
if(c>=80)if(B.a.A(c,b1)===0)if(B.a.A(b,b1)===0)if(B.a.A(a,b1)===0)if(c+b===e.length)o=d<2&&a>b
if(o)throw A.b(B.d1)
a0=A.tO(e,c)
o=A.aT(a0,t.v)
B.b.bh(o,new A.jG())
for(j=o.length,a1=0,a2=0;a2<j;++a2){a3=o[a2]
if(a3.b===0){a4=a3.c
a4=B.a.A(a4,b1)!==0||a4<a1||a4+B.a.q(a3.d+4095,b1)*4096>a}else a4=!0
if(a4)throw A.b(A.C("\u65e0\u6548\u7684 Packages \u6587\u4ef6\u6570\u636e\uff1a"+a3.a,b0,b0))
a1=a3.c+B.a.q(a3.d+4095,b1)*4096}a5=A.k(b2,72,76).getUint32(0,!0)
a6=A.k(b2,76,80).getUint32(0,!0)
a7=A.k(b2,80,84).getUint32(0,!0)
if(a7<136)throw A.b(B.bM)
o=a5*a7
A.cN(b2,a6,o,"RSB AutoPool \u8868")
if(a6+o>B.b.gaS(m).c)throw A.b(B.d2)
a8=A.i([],t.t)
for(l=0;l<a5;++l){a9=a6+l*a7
if(A.ov(b2,a9).toUpperCase()==="PACKAGES_AUTOPOOL")B.b.k(a8,a9)}if(a8.length===1){o=B.b.gak(a8)+128
o=A.k(b2,o,o+4).getUint32(0,!0)!==c+a}else o=!0
if(o)throw A.b(B.cT)
return new A.jD(n,f,e,a0,d,c,b,a,B.b.gak(a8))},
tO(a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=A.k(a2,76,80).getUint32(0,!0),a1=A.k(a2,72,76).getUint32(0,!0)
A.cN(a2,a0,a1,"Packages \u8def\u5f84\u7d22\u5f15")
if(a0<80||a0+a1>a3||B.a.A(a1,4)!==0)throw A.b(B.bN)
s=t.N
r=A.am(s,t.S)
q=A.i([],t.cs)
p=A.aS(s)
for(s=r.$ti.h("aR<1>"),o=s.h("l.E"),n=0;n<a1;){m=A.aT(new A.aR(r,s),o)
l=m.length
k=""
j=0
for(;j<m.length;m.length===l||(0,A.W)(m),++j){i=m[j]
h=r.t(0,i)
h.toString
if(h<n)r.fJ(0,i)
else k=i}for(;;n=g){g=n+4
if(g>a1)throw A.b(B.bU)
m=a0+n
f=A.k(a2,m,m+4).getUint32(0,!0)
e=f&255
d=(f>>>8)*4
if(d!==0){if(d<g||d>=a1)throw A.b(B.c9)
r.i(0,k,d)}if(e===0){n=g
break}k+=A.Y(e)}if(n+12>a1)throw A.b(B.bV)
c=a0+n
m=c+4
b=A.k(a2,c,m).getUint32(0,!0)
a=A.bw(k,"\\","/")
if(!p.k(0,a.toUpperCase()))throw A.b(A.C("\u91cd\u590d\u7684 Packages \u6587\u4ef6\u8def\u5f84\uff1a"+a,null,null))
l=c+8
B.b.k(q,new A.aW(a,b,A.k(a2,m,m+4).getUint32(0,!0),A.k(a2,l,l+4).getUint32(0,!0),c))
n+=12+(b===1?20:0)}if(n!==a1)throw A.b(B.bO)
return q},
uz(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f="Zstandard \u5e27\u5934",e=null
A.cN(a,0,5,f)
if(A.k(a,0,4).getUint32(0,!0)!==4247762216)throw A.b(B.cE)
s=a.length
if(4>=s)return A.a(a,4)
r=a[4]
if((r&24)!==0)throw A.b(B.bS)
q=(r&32)!==0
p=r>>>6
o=B.V[r&3]
if(p===0)n=q?1:0
else{if(!(p<4))return A.a(B.an,p)
n=B.an[p]}m=5+(q?0:1)+o+n
A.cN(a,0,m,f)
for(;;){if(m>=0)l=m+3>s
else l=!0
if(l)A.d(A.C("Zstandard \u5757\u5934 \u8d8a\u754c\u6216\u6587\u4ef6\u5df2\u622a\u65ad",e,e))
if(!(m>=0&&m<s))return A.a(a,m)
l=a[m]
k=m+1
if(!(k<s))return A.a(a,k)
k=a[k]
j=m+2
if(!(j<s))return A.a(a,j)
i=l|k<<8|a[j]<<16
h=i>>>1&3
if(h===3)throw A.b(B.cv)
m+=3
g=h===1?1:i>>>3
l=m+g>s
if(l)A.d(A.C("Zstandard \u5757 \u8d8a\u754c\u6216\u6587\u4ef6\u5df2\u622a\u65ad",e,e))
m+=g
if((i&1)!==0)break}if((r&4)!==0)m+=4
A.cN(a,0,m,"Zstandard \u5e27\u6821\u9a8c\u548c")
return m},
tW(a,b,c,d){var s,r
for(s=a.length,r=b;r<c;++r){if(!(r<s))return A.a(a,r)
if(a[r]!==0)throw A.b(A.C(d+" \u4e0d\u662f\u5168\u96f6",null,null))}},
kQ(a,b,c){var s
A.ol(c)
s=A.k(a,b,b+4)
s.$flags&2&&A.c(s,11)
s.setUint32(0,c,!0)},
ol(a){if(a<0||a>4294967295)throw A.b(B.B)},
cN(a,b,c,d){var s=b+c>a.length
if(s)throw A.b(A.C(d+" \u8d8a\u754c\u6216\u6587\u4ef6\u5df2\u622a\u65ad",null,null))},
ov(a,b){var s,r=b+128,q=a.length,p=b
for(;;){if(p<r){if(!(p<q))return A.a(a,p)
s=a[p]!==0}else s=!1
if(!s)break;++p}if(p===r)throw A.b(B.bv)
return A.bL(A.E(a,b,p),0,null)},
hI:function hI(a){this.e=a},
lm:function lm(){},
ln:function ln(){},
lr:function lr(){},
kS:function kS(a,b){this.a=a
this.b=b},
kT:function kT(){},
jD:function jD(a,b,c,d,e,f,g,h,i){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i},
jE:function jE(){},
jF:function jF(){},
jG:function jG(){},
aX:function aX(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
aW:function aW(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
I(a){var s,r,q=new A.cA(A.i([],t.a))
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.W)(a),++r)q.k(0,a[r])
return q.bP()},
ak(a){var s,r
if(a<0||a>=4294967295)throw A.b(B.cO)
s=new Uint8Array(4)
r=J.eP(B.d.gR(s))
r.$flags&2&&A.c(r,11)
r.setUint32(0,a,!0)
return s},
ar(a,b){var s,r=b.length,q=t.t,p=A.i([],q),o=r
do{B.b.dH(p,0,o&255)
o=o/256|0}while(o!==0)
s=A.i([a],q)
if(r<128)q=A.i([r],q)
else{q=A.i([(p.length|128)>>>0],q)
B.b.b6(q,p)}return A.I(A.i([s,q,b],t.q))},
kJ(a){var s,r,q,p,o
if(a.a)throw A.b(A.K("DER integer must be positive",null))
s=a.ah(0,16)
if((s.length&1)===1)s="0"+s
r=A.i([],t.t)
for(q=s.length,p=0;p<q;p=o){o=p+2
r.push(A.hB(B.e.a7(s,p,o),null,16))}if((B.b.gaS(r)&128)!==0)B.b.dH(r,0,0)
return A.ar(2,r)},
kM(a){var s,r,q,p,o,n,m=t.bt,l=A.aT(new A.aC(A.i(a.split("."),t.s),t.e4.a(A.uK()),m),m.h("ac.E"))
m=l.length
if(0>=m)return A.a(l,0)
s=l[0]
if(1>=m)return A.a(l,1)
m=t.t
s=A.i([40*s+l[1]],m)
B.b.b6(s,A.cx(l,2,null,A.M(l).c))
r=A.i([],m)
for(q=s.length,p=0;p<s.length;s.length===q||(0,A.W)(s),++p){o=s[p]
n=A.i([o&127],m)
o=B.a.q(o,128)
while(o>0){B.b.dH(n,0,o&127|128)
o=B.a.q(o,128)}B.b.b6(r,n)}return A.ar(6,r)},
mn(a){var s=t.t,r=t.q
return A.ar(48,A.I(A.i([A.ar(48,A.I(A.i([A.kM("1.2.840.113549.1.1.1"),A.i([5,0],s)],r))),A.ar(3,A.I(A.i([A.i([0],s),A.ar(48,A.I(A.i([A.kJ(a.a),A.kJ(a.b)],r)))],r)))],r)))},
oy(a,b){var s,r,q,p,o=A.nA(A.iB(),"0609608648016503040201")
o.bN(!0,new A.e9(b,t.eZ))
s=o.d
s===$&&A.e()
if(!s)A.d(A.O("Signer was not initialised for signature generation"))
r=new Uint8Array(32)
s=o.b
s.ag()
s.ap(a,0,a.length)
s.cg(r,0)
a=o.eq(r)
s=o.a
q=s.gaV()
p=new Uint8Array(q)
return B.d.aP(p,0,s.bO(a,0,a.length,p,0))},
pV(a,b){var s,r,q,p,o,n,m,l=$.lx(),k=J.cX(16,t.N)
for(s=0;s<16;++s)k[s]=B.e.dQ(B.a.ah(l.fG(256),16),2,"0")
r=A.nZ(B.b.bx(k),16).v(0,$.al())
q=t.t
p=t.q
o=A.ar(48,A.I(A.i([A.kM("1.2.840.113549.1.1.11"),A.i([5,0],q)],p)))
n=A.ar(48,A.I(A.i([A.ar(49,A.ar(48,A.I(A.i([A.kM("2.5.4.3"),A.ar(12,B.o.I("C-Editor Local APK"))],p))))],p)))
m=A.ar(48,A.I(A.i([A.ar(160,A.kJ($.mS())),A.kJ(r),o,n,A.ar(48,A.I(A.i([A.ar(24,B.F.I("20200101000000Z")),A.ar(24,B.F.I("21200101000000Z"))],p))),n,A.mn(b)],p)))
return new A.dz(a,b,A.ar(48,A.I(A.i([m,o,A.ar(3,A.I(A.i([A.i([0],q),A.oy(m,a)],p)))],p))))},
na(a){var s,r,q,p,o,n,m
if(!J.L(a.t(0,"version"),1))throw A.b(B.ch)
s=new A.hY(a)
r=s.$1("n")
q=s.$1("e")
p=A.oH(r,q,s.$1("d"),s.$1("p"),s.$1("q"))
o=a.t(0,"certificateDer")
if(typeof o!="string"||o.length>24e3)throw A.b(B.ci)
n=B.a4.I(o)
m=new A.c4(r,q)
A.oG(n,m)
return new A.dz(p,m,n)},
oH(a,b,c,d,e){var s,r,q,p,o,n,m,l=B.a.q(a.gC(0),2),k=!0
if(a.J(0,$.af())>0)if(a.gC(0)>=2048)if(a.gC(0)<=4096){s=b.J(0,A.d8(65537))
if(s===0){s=$.al()
if(c.J(0,s)>0)if(c.J(0,a)<0)if(d.J(0,s)>0)if(e.J(0,s)>0){s=d.J(0,e)
if(s!==0)if(!d.gfw(0))if(!e.gfw(0)){s=l-1
if(d.gC(0)>=s){r=l+2
if(d.gC(0)<=r)if(e.gC(0)>=s)if(e.gC(0)<=r){k=d.U(0,e).J(0,a)
k=k!==0}}}}}}if(k)throw A.b(B.cy)
k=$.al()
q=d.al(0,k)
p=e.al(0,k)
o=q.U(0,p)
n=q.V(0,q.fU(0,p)).U(0,p)
s=c.U(0,b).A(0,n).J(0,k)
if(s!==0)throw A.b(B.bA)
s=b.dN(0,o)
r=new A.bn(d,e,a,s)
m=d.U(0,e).J(0,a)
if(m!==0)A.d(A.ba("modulus inconsistent with RSA p and q",null,null))
r.e=s.dN(0,d.al(0,k).U(0,e.al(0,k)))
return r},
ow(a,b,c){var s,r,q,p,o,n,m,l=b+2
if(l>c)throw A.b(B.am)
s=a.length
if(!(b<s))return A.a(a,b)
r=a[b]
q=b+1
if(!(q<s))return A.a(a,q)
p=a[q]
if(p>=128){o=p&127
q=!0
if(o!==0)if(o<=4)if(l+o<=c){if(!(l<s))return A.a(a,l)
q=a[l]===0}if(q)throw A.b(B.bQ)
for(p=0,n=0;n<o;++n,l=m){m=l+1
if(!(l<s))return A.a(a,l)
p=p*256+a[l]}if(p<128)throw A.b(B.ct)}s=l+p
if(s>c)throw A.b(B.am)
return new A.h6(a,r,b,l,s)},
om(a,b){var s,r,q=a.length,p=b.length
if(q!==p)return!1
for(s=0;s<q;++s){r=a[s]
if(!(s<p))return A.a(b,s)
if(r!==b[s])return!1}return!0},
oG(a,b){var s,r,q,p,o,n=a.length,m=A.ow(a,0,n)
if(m.b!==48||m.e!==n)throw A.b(B.cf)
s=m.fo()
n=s.length
r=!0
if(n===3){if(0>=n)return A.a(s,0)
if(s[0].b===48){if(2>=n)return A.a(s,2)
r=s[2].b!==3}}if(r)throw A.b(B.cD)
if(0>=n)return A.a(s,0)
q=s[0].fo()
n=q.length
if(n!==0){if(0>=n)return A.a(q,0)
r=q[0].b===160}else r=!1
p=r?6:5
if(n>p){if(!(p<n))return A.a(q,p)
n=q[p]
n=!A.om(A.E(n.a,n.c,n.e),A.mn(b))}else n=!0
if(n)throw A.b(B.cK)
if(1>=s.length)return A.a(s,1)
n=s[1]
r=!0
if(A.om(A.E(n.a,n.c,n.e),A.ar(48,A.I(A.i([A.kM("1.2.840.113549.1.1.11"),A.i([5,0],t.t)],t.q))))){if(2>=s.length)return A.a(s,2)
n=s[2]
if(A.E(n.a,n.d,n.e).length!==0){if(2>=s.length)return A.a(s,2)
n=s[2]
n=A.E(n.a,n.d,n.e)
if(0>=n.length)return A.a(n,0)
n=n[0]!==0}else n=r}else n=r
if(n)throw A.b(B.cV)
o=A.nA(A.iB(),"0609608648016503040201")
o.bN(!1,new A.ea(b,t.bL))
if(0>=s.length)return A.a(s,0)
n=s[0]
n=A.E(n.a,n.c,n.e)
if(2>=s.length)return A.a(s,2)
r=s[2]
if(!o.jR(n,new A.fL(A.E(A.E(r.a,r.d,r.e),1,null))))throw A.b(B.cH)},
bv(a,b,c,d){return A.vh(a,b,c,d)},
vh(b3,b4,b5,b6){var s=0,r=A.x(t.H),q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2
var $async$bv=A.y(function(b7,b8){if(b7===1)return A.u(b8,r)
for(;;)switch(s){case 0:b1={}
A.an(b5)
s=2
return A.j(A.ci(b3),$async$bv)
case 2:q=b8
p=q.f
s=3
return A.j(A.aH(b3,q.a,q.b),$async$bv)
case 3:o=b8
n=new Uint8Array(A.T(q.e))
m=A.k(n,0,null)
m.$flags&2&&A.c(m,11)
m.setUint32(16,p,!0)
m=B.a.q(p+1048576-1,1048576)
l=o.length
k=B.a.q(l+1048576-1,1048576)
j=n.length
i=B.a.q(j+1048576-1,1048576)
h=A.iB()
g=t.t
h.ap(new Uint8Array(A.T(A.i([90],g))),0,1)
h.ap(A.ak(m+k+i),0,4)
b1.a=0
f=new A.lv(b1,h,b6,p+l+j)
e=0
case 4:if(!(e<p)){s=6
break}m=b5.$0()
if(m==null?!1:m)A.d(B.k)
b2=f
s=7
return A.j(A.aH(b3,e,Math.min(1048576,p-e)),$async$bv)
case 7:b2.$1(b8)
case 5:e+=1048576
s=4
break
case 6:for(m=[o,n],k=m.length,d=0;d<k;++d){c=m[d]
for(i=c.length,e=0;e<i;e=a){b=b5.$0()
if(b==null?!1:b)A.d(B.k)
a=e+1048576
f.$1(A.E(c,e,Math.min(a,i)))}}a0=new Uint8Array(32)
h.cg(a0,0)
m=t.q
k=A.I(A.i([A.ak(259),A.I(A.i([A.ak(32),a0],m))],m))
k=A.I(A.i([A.ak(k.length),k],m))
k=A.I(A.i([A.ak(k.length),k],m))
i=b4.c
i=A.I(A.i([A.ak(i.length),i],m))
i=A.I(A.i([A.ak(i.length),i],m))
g=A.i([],g)
a1=A.I(A.i([k,i,A.I(A.i([A.ak(g.length),g],m))],m))
a2=A.oy(a1,b4.a)
g=A.I(A.i([A.ak(a1.length),a1],m))
i=A.I(A.i([A.ak(259),A.I(A.i([A.ak(a2.length),a2],m))],m))
i=A.I(A.i([A.ak(i.length),i],m))
i=A.I(A.i([A.ak(i.length),i],m))
k=A.mn(b4.b)
a3=A.I(A.i([g,i,A.I(A.i([A.ak(k.length),k],m))],m))
k=A.I(A.i([A.ak(a3.length),a3],m))
a4=A.I(A.i([A.ak(k.length),k],m))
k=A.ak(4+a4.length)
a5=A.I(A.i([A.I(A.i([k,new Uint8Array(4)],m)),A.ak(1896449818),a4],m))
a6=a5.length+24
k=A.ak(a6)
k=A.I(A.i([k,new Uint8Array(4)],m))
i=A.ak(a6)
a7=A.I(A.i([k,a5,A.I(A.i([i,new Uint8Array(4)],m)),B.F.I("APK Sig Block 42")],m))
a8=p+a7.length
m=a8+l
a9=m+j
if(a9>=4294967295)throw A.b(B.c5)
b0=new Uint8Array(A.T(n))
l=A.k(b0,0,null)
l.$flags&2&&A.c(l,11)
l.setUint32(16,a8,!0)
A.an(b5)
s=8
return A.j(b3.aw(p,a7),$async$bv)
case 8:s=9
return A.j(b3.aw(a8,o),$async$bv)
case 9:s=10
return A.j(b3.aw(m,b0),$async$bv)
case 10:s=11
return A.j(b3.aZ(0,a9),$async$bv)
case 11:s=12
return A.j(b3.S(),$async$bv)
case 12:b6.$2(1,"APK v2 \u7b7e\u540d\u5b8c\u6210")
return A.v(null,r)}})
return A.w($async$bv,r)},
dz:function dz(a,b,c){this.a=a
this.b=b
this.c=c},
hY:function hY(a){this.a=a},
h6:function h6(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
lv:function lv(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
uQ(a,b){var s,r,q,p,o,n
if(a<0)throw A.b(A.ba(a,null,null))
s=a+67108864
for(r=b.length,q=0;q<r;++q){p=b[q]
o=p.a
n=p.b
if(o<0||n<0)throw A.b(A.K("APK member byte counts must be nonnegative",null))
s+=n-o}return s<67108864?67108864:s},
eW:function eW(a,b){this.b=a
this.d=b},
bV:function bV(a,b,c){this.a=a
this.b=b
this.e=c},
eM(a){var s=0,r=A.x(t.m),q,p,o,n
var $async$eM=A.y(function(b,c){if(b===1)return A.u(c,r)
for(;;)switch(s){case 0:p=t.m
o=A
n=A
s=3
return A.j(A.J(A.p(a.getDirectory()),p),$async$eM)
case 3:q=o.J(n.p(c.getDirectoryHandle("c_editor_apk_testing",{create:!0})),p)
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$eM,r)},
hy(a){var s=0,r=A.x(t.m),q,p,o
var $async$hy=A.y(function(b,c){if(b===1)return A.u(c,r)
for(;;)switch(s){case 0:p=A
o=A
s=3
return A.j(A.eM(a),$async$hy)
case 3:q=p.J(o.p(c.getDirectoryHandle("jobs",{create:!0})),t.m)
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$hy,r)},
dq(a,b){return A.vf(a,b)},
vf(a,b){var s=0,r=A.x(t.H),q,p=2,o=[],n,m,l,k,j,i,h
var $async$dq=A.y(function(c,d){if(c===1){o.push(d)
s=p}for(;;)switch(s){case 0:i=A.aJ("^job_[a-zA-Z0-9_]+$",!0)
if(!i.b.test(b)){s=1
break}n=0
i=t.H
l=t.X
case 3:k=n
if(typeof k!=="number"){q=k.aH()
s=1
break}if(!(k<8)){s=4
break}p=6
s=9
return A.j(A.hy(a),$async$dq)
case 9:m=d
s=10
return A.j(A.J(A.p(m.removeEntry(b,{recursive:!0})),l),$async$dq)
case 10:s=1
break
p=2
s=8
break
case 6:p=5
h=o.pop()
if(J.L(n,7)){s=1
break}k=n
if(typeof k!=="number"){q=k.v()
s=1
break}s=11
return A.j(A.nl(new A.bA(1000*(50*(k+1))),i),$async$dq)
case 11:s=8
break
case 5:s=2
break
case 8:k=n
if(typeof k!=="number"){q=k.v()
s=1
break}n=k+1
s=3
break
case 4:case 1:return A.v(q,r)
case 2:return A.u(o.at(-1),r)}})
return A.w($async$dq,r)},
eU:function eU(){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null},
dv:function dv(a,b){this.a=a
this.b=b},
dy:function dy(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=!1},
eL(a){return A.uA(a)},
uA(a){var s=0,r=A.x(t.m),q,p=2,o=[],n,m,l,k,j,i,h,g,f,e
var $async$eL=A.y(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:if(!("createSyncAccessHandle" in a))throw A.b(B.z)
k=new A.iD()
$.mN()
j=$.lY.$0()
k.a=j
k.b=null
n=k
j=t.H,i=t.m
case 3:p=6
s=9
return A.j(A.J(A.p(a.createSyncAccessHandle()),i),$async$eL)
case 9:h=c
q=h
s=1
break
p=2
s=8
break
case 6:p=5
e=o.pop()
m=A.a3(e)
l=!1
try{l=A.r(A.p(m).name)==="NoModificationAllowedError"}catch(d){}if(!l||n.gjc()>=3000)throw e
s=10
return A.j(A.nl(B.b9,j),$async$eL)
case 10:s=8
break
case 5:s=2
break
case 8:s=3
break
case 4:case 1:return A.v(q,r)
case 2:return A.u(o.at(-1),r)}})
return A.w($async$eL,r)},
tN(a){var s,r,q,p,o,n,m,l,k="counters",j="nextIndex"
if(a.length===0)return A.am(t.N,t.gg)
s=B.q.dC(B.R.bK(a),null)
r=t.eO
if(!r.b(s)||!J.L(s.t(0,"version"),1)||!r.b(s.t(0,k)))throw A.b(B.bP)
q=A.am(t.N,t.gg)
for(p=r.a(s.t(0,k)).gcj(),p=p.gE(p);p.u();){o=p.gD()
n=o.b
o=o.a
if(typeof o!="string"||!r.b(n)||typeof n.t(0,"source")!="string"||!A.cM(n.t(0,j)))throw A.b(B.ck)
m=A.r(n.t(0,"source"))
l=A.A(n.t(0,j))
if(B.o.I(m).length>4096||l<1||l>2147483647||A.hz(m,0).toLowerCase()!==o)throw A.b(B.cg)
q.i(0,o,new A.em(m,l))}return q},
tD(a,b,c){var s,r,q,p,o,n,m,l=A.hz(a,b).toLowerCase(),k=c.ae(l)?b+1:b,j=A.aJ("^level_test_([1-9][0-9]*)_",!0).cq(l)
if(j==null)s=null
else{r=j.b
if(1>=r.length)return A.a(r,1)
r=r[1]
r.toString
s=A.lX(r,null)}if(s==null)return k
for(r=new A.bF(c,c.r,c.e,A.q(c).h("bF<2>")),q=b+1,p=b>0,o=b===s;r.u();){n=r.d
m=n.b
if(m<=s||A.hz(n.a,s).toLowerCase()!==l)continue
m=p&&o?m:q
if(m>k)k=m}return k},
b7(b5,b6){var s=0,r=A.x(t.N),q,p=2,o=[],n=[],m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4
var $async$b7=A.y(function(b7,b8){if(b7===1){o.push(b8)
s=p}for(;;)A:switch(s){case 0:a9=B.b.gby(A.bw(b6,"\\","/").split("/"))
if(B.o.I(A.r(a9)).length>4096)throw A.b(B.E)
s=3
return A.j(A.eM(b5),$async$b7)
case 3:m=b8
a0=t.m
b3=A
s=5
return A.j(A.J(A.p(m.getFileHandle("output_names.lock",{create:!0})),a0),$async$b7)
case 5:s=4
return A.j(b3.eL(b8),$async$b7)
case 4:l=b8
p=6
s=9
return A.j(A.J(A.p(m.getFileHandle("output_names.json",{create:!0})),a0),$async$b7)
case 9:k=b8
if(!("createWritable" in k))throw A.b(B.z)
s=10
return A.j(A.J(A.p(k.getFile()),a0),$async$b7)
case 10:j=b8
if(A.A(j.size)>1048576)throw A.b(B.E)
i=null
p=12
b3=A
b4=A
s=15
return A.j(A.J(A.p(j.arrayBuffer()),t.h),$async$b7)
case 15:i=b3.tN(b4.lV(b8,0,null))
p=6
s=14
break
case 12:p=11
b0=o.pop()
if(A.a3(b0) instanceof A.h)throw A.b(B.E)
else throw b0
s=14
break
case 11:s=6
break
case 14:h=A.hz(a9,0).toLowerCase()
a2=J.b0(i,h)
a3=a2==null?null:a2.b
g=a3==null?0:a3
for(;;){a2=g
if(typeof a2!=="number"){q=a2.cG()
n=[1]
s=7
break A}if(!(a2<=2147483646))break
f=A.tD(a9,g,i)
if(J.L(f,g))break
g=f}a2=g
if(typeof a2!=="number"){q=a2.bg()
n=[1]
s=7
break}if(a2>2147483646)throw A.b(B.E)
e=A.hz(a9,g)
a2=i
a4=J.b0(i,h)
a4=a4==null?null:a4.a
if(a4==null)a4=a9
a5=g
if(typeof a5!=="number"){q=a5.v()
n=[1]
s=7
break}J.dt(a2,h,new A.em(a4,a5+1))
a5=t.N
d=A.am(a5,t.gs)
for(a2=i,a2=new A.a8(a2,A.q(a2).h("a8<1,2>")).gE(0),a4=t.K;a2.u();){a6=a2.d
a6.toString
c=a6
a6=c.a
a7=c.b
J.dt(d,a6,A.cs(["source",a7.a,"nextIndex",a7.b],a5,a4))}b=new Uint8Array(A.T(B.o.I(B.q.bt(A.cs(["version",1,"counters",d],a5,a4),null))))
if(J.a6(b)>1048576)throw A.b(B.E)
s=16
return A.j(A.J(A.p(k.createWritable()),a0),$async$b7)
case 16:a=b8
p=18
d=t.X
s=21
return A.j(A.J(A.p(a.write(b)),d),$async$b7)
case 21:s=22
return A.j(A.J(A.p(a.close()),d),$async$b7)
case 22:p=6
s=20
break
case 18:p=17
b1=o.pop()
p=24
s=27
return A.j(A.J(A.p(a.abort()),t.X),$async$b7)
case 27:p=17
s=26
break
case 24:p=23
b2=o.pop()
s=26
break
case 23:s=17
break
case 26:throw b1
s=20
break
case 17:s=6
break
case 20:q=e
n=[1]
s=7
break
n.push(8)
s=7
break
case 6:n=[2]
case 7:p=2
l.close()
s=n.pop()
break
case 8:case 1:return A.v(q,r)
case 2:return A.u(o.at(-1),r)}})
return A.w($async$b7,r)},
em:function em(a,b){this.a=a
this.b=b},
dp(a){return A.vd(a)},
vd(a){var s=0,r=A.x(t.gf),q,p=2,o=[],n,m,l,k,j,i,h
var $async$dp=A.y(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:if(!("estimate" in a)){q=B.a2
s=1
break}p=4
s=7
return A.j(A.J(A.p(a.estimate()),t.m),$async$dp)
case 7:n=c
m=A.eF(n.quota)
l=A.eF(n.usage)
k=m!=null&&m>=0?m:null
j=l!=null&&l>=0?l:null
q=new A.dA(k,j)
s=1
break
p=2
s=6
break
case 4:p=3
h=o.pop()
q=B.a2
s=1
break
s=6
break
case 3:s=2
break
case 6:case 1:return A.v(q,r)
case 2:return A.u(o.at(-1),r)}})
return A.w($async$dp,r)},
l7(a){return A.uD(a)},
uD(a){var s=0,r=A.x(t.b),q,p=2,o=[],n,m,l
var $async$l7=A.y(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:p=4
if(!("persisted" in a)){q=null
s=1
break}s=7
return A.j(A.J(A.p(a.persisted()),t.y),$async$l7)
case 7:n=c
q=n
s=1
break
p=2
s=6
break
case 4:p=3
l=o.pop()
q=null
s=1
break
s=6
break
case 3:s=2
break
case 6:case 1:return A.v(q,r)
case 2:return A.u(o.at(-1),r)}})
return A.w($async$l7,r)},
l6(a){var s,r,q,p,o,n=null
try{s=A.p(a)
r=A.r(s.name)
if(!B.eK.G(0,r))return B.a1
q=null
try{q=A.r(s.message)}catch(p){}o=A.eT(n,n,n,n,n,r,n,n,A.lu(q),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
return o}catch(p){return B.a1}},
le(a,b,c){var s=0,r=A.x(t.fk),q,p,o
var $async$le=A.y(function(d,e){if(d===1)return A.u(e,r)
for(;;)switch(s){case 0:s=3
return A.j(A.dp(a),$async$le)
case 3:o=e
if(b<0||c<0)A.d(A.K("APK storage byte counts must be nonnegative",null))
p=o.gaX()
if(o.gaX()!=null)o.gaX()
q=new A.eW(b+c+67108864,p)
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$le,r)},
v4(a){var s,r,q
try{s=A.r(A.p(a).name)
r=J.L(s,"QuotaExceededError")||J.L(s,"NS_ERROR_DOM_QUOTA_REACHED")
return r}catch(q){return!1}},
dA:function dA(a,b){this.a=a
this.b=b},
mt(a){if(a<0||a>=4294967295)throw A.b(B.ag)},
ci(a){var s=0,r=A.x(t.eh),q,p,o,n,m,l,k,j,i,h,g,f,e,d,c
var $async$ci=A.y(function(b,a0){if(b===1)return A.u(a0,r)
for(;;)switch(s){case 0:s=3
return A.j(a.Z(0),$async$ci)
case 3:c=a0
A.mt(c)
if(c<22)throw A.b(B.cU)
p=Math.max(0,c-65557)
s=4
return A.j(A.aH(a,p,c-p),$async$ci)
case 4:o=a0
m=o.length
l=m-22
for(;;){if(!(l>=0)){n=-1
break}if(A.k(o,0,null).getUint32(l,!0)===101010256&&l+22+A.k(o,0,null).getUint16(l+20,!0)===m){n=l
break}--l}if(n<0)throw A.b(B.bn)
k=new Uint8Array(A.T(B.d.bj(o,n)))
j=A.k(k,0,null).getUint16(10,!0)
i=A.k(k,0,null).getUint32(12,!0)
h=A.k(k,0,null).getUint32(16,!0)
if(A.k(k,0,null).getUint16(4,!0)!==0||A.k(k,0,null).getUint16(6,!0)!==0||A.k(k,0,null).getUint16(8,!0)!==j)throw A.b(B.cw)
if(j===65535||i===4294967295||h===4294967295)throw A.b(B.bh)
if(i>67108864||h+i!==p+n)throw A.b(B.bT)
s=h>=24?5:7
break
case 5:s=8
return A.j(A.aH(a,h-24,24),$async$ci)
case 8:g=a0
s=B.a3.fq(B.d.bj(g,8),!0)==="APK Sig Block 42"?9:11
break
case 9:f=A.k(g,0,null).getUint32(0,!0)
if(A.k(g,0,null).getUint32(4,!0)!==0||f<24||f+8>h)throw A.b(B.cF)
e=h-f-8
s=12
return A.j(A.aH(a,e,8),$async$ci)
case 12:d=a0
if(A.k(d,0,null).getUint32(0,!0)!==f||A.k(d,0,null).getUint32(4,!0)!==0)throw A.b(B.bi)
s=10
break
case 11:e=h
case 10:s=6
break
case 7:e=h
case 6:q=new A.eY(h,i,j,k,e)
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$ci,r)},
oR(a){var s,r=a.toUpperCase()
if(!B.e.ac(r,"META-INF/"))return!1
s=B.e.bB(r,9)
return r==="META-INF/MANIFEST.MF"||B.e.ac(s,"SIG-")||B.b.bI(A.i([".SF",".RSA",".DSA",".EC"],t.s),B.e.gjl(r))},
ok(a){var s,r,q,p
for(s=a.length,r=0;r<s;){if(r+4>s){if(B.d.ck(new Uint8Array(a.subarray(r,A.mm(r,null,s))),new A.kB()))return
throw A.b(B.bd)}q=A.k(a,0,null).getUint16(r,!0)
p=A.k(a,0,null).getUint16(r+2,!0)
if(q===1)throw A.b(B.cZ)
r+=4+p
if(r>s)throw A.b(B.cR)}},
ty(a){var s,r,q,p,o,n=new A.cA(A.i([],t.a))
for(s=a.length,r=0;q=r+4,q<=s;r=o){p=A.k(a,0,null).getUint16(r,!0)
o=q+A.k(a,0,null).getUint16(r+2,!0)
if(p!==0&&p!==55605)n.k(0,A.E(a,r,o))}return n.bP()},
pW(a,b,c){var s,r,q,p=A.am(t.N,t.I)
for(s=c.length,r=0;r<s;++r){q=c[r]
p.i(0,q.a,q)}return new A.eX(a,b,c,p)},
dB(a6){var s=0,r=A.x(t.as),q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5
var $async$dB=A.y(function(a7,a8){if(a7===1)return A.u(a8,r)
for(;;)switch(s){case 0:s=3
return A.j(A.ci(a6),$async$dB)
case 3:a1=a8
s=4
return A.j(A.aH(a6,a1.a,a1.b),$async$dB)
case 4:a2=a8
a3=A.i([],t.Y)
a4=A.aS(t.N)
a5=A.aS(t.S)
for(p=a1.d,o=a2.length,n=t.L,m=a1.f,l=0,k=0;k<p;++k,l=h){if(l+46>o||A.k(a2,0,null).getUint32(l,!0)!==33639248)throw A.b(B.cp)
j=46+A.k(a2,0,null).getUint16(l+28,!0)
i=j+A.k(a2,0,null).getUint16(l+30,!0)
h=l+(i+A.k(a2,0,null).getUint16(l+32,!0))
if(h>o)throw A.b(B.cI)
g=A.E(a2,l,h)
f=A.E(g,46,j)
e=A.k(g,0,null).getUint16(8,!0)
if((e&8257)!==0)A.d(B.cS)
if((e&2048)!==0){n.a(f)
d=new A.hs(!1).em(f,0,null,!0)}else d=B.b3.bK(f)
if(d.length===0||B.e.G(d,"\x00")||!a4.k(0,d))throw A.b(A.C("Invalid or duplicate APK entry: "+d,null,null))
c=A.k(g,0,null).getUint32(24,!0)
b=A.k(g,0,null).getUint32(20,!0)
a=A.k(g,0,null).getUint32(42,!0)
if(c===4294967295||b===4294967295||a===4294967295||A.k(g,0,null).getUint16(34,!0)!==0)throw A.b(B.c8)
if(!a5.k(0,a)||a+30>m)throw A.b(B.cJ)
A.ok(A.E(g,j,i))
a0=A.k(g,0,null).getUint16(10,!0)
j=a0===0
if(!j&&a0!==8)throw A.b(A.C("Unsupported APK ZIP compression: "+a0,null,null))
if(j&&c!==b)throw A.b(B.bH)
B.b.k(a3,new A.ax(d,c,b,A.k(g,0,null).getUint32(16,!0),a0,g,f,a,e))}if(l!==o)throw A.b(B.bC)
q=A.pW(a6,a1,A.lS(a3,t.I))
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$dB,r)},
u5(a,b){var s,r,q=a.length,p=b.length
if(q!==p)return!1
for(s=0;s<q;++s){r=a[s]
if(!(s<p))return A.a(b,s)
if(r!==b[s])return!1}return!0},
eY:function eY(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.d=c
_.e=d
_.f=e},
ax:function ax(a,b,c,d,e,f,g,h,i){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i},
kB:function kB(){},
dc:function dc(a,b,c){this.a=a
this.b=b
this.c=c},
eX:function eX(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
hZ:function hZ(a,b){this.a=a
this.b=b},
i_:function i_(){},
i0:function i0(){},
i3:function i3(a,b,c){this.a=a
this.b=b
this.c=c},
i4:function i4(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
i1:function i1(){},
i2:function i2(){},
ev:function ev(a){this.a=a},
h3:function h3(a,b,c){var _=this
_.e=a
_.b=0
_.c=b
_.a=c},
b1(a,b,c){return new A.X(a,b,c)},
uC(a){var s
A:{if(a instanceof A.X){s=a.c
break A}if(a instanceof A.bV){s=a.e
break A}s=null
break A}return s},
uB(a,b,c,d){var s,r,q=null,p=A.aJ("sign|identity|backup|restore",!1),o=p.b.test(d+" "+c)
A:{p=a instanceof A.X
if(p){s=a.a
s=s!=="signing"&&s!=="invalidSigningBackup"}else s=!1
if(s){s=a.b
break A}if(a instanceof A.bV){s=A.i([],t.s)
s=B.b.fA(s," \xb7 ")
break A}if(a instanceof A.h&&!o){s=a.a
break A}if(a instanceof A.bo&&!o){s=a.a
break A}s=q
break A}B:{if(p){p="ApkExportException"
break B}if(a instanceof A.bV){p="ApkStorageAccessException"
break B}if(a instanceof A.h){p="FormatException"
break B}if(a instanceof A.bo){p="StateError"
break B}if(t.G.b(a)){p="RangeError"
break B}if(a instanceof A.aO){p="ArgumentError"
break B}if(t.d0.b(a)){p="UnsupportedError"
break B}if(t.c.b(a)){p="TypeError"
break B}p=A.aL(J.n6(a).a,q)
break B}r=A.eT(q,q,q,q,q,p,q,b,A.lu(s),c,q,q,q,q,q,q,q,d,q,q,q,q,q,q,q,q,q,q)
s=A.uC(a)
p=s==null?q:s.ct(r)
return p==null?r:p},
X:function X(a,b,c){this.a=a
this.b=b
this.c=c},
bt(a){var s,r,q,p,o="0123456789abcdef",n=a.length,m=n*2,l=new Uint8Array(m)
for(s=0,r=0;s<n;++s){q=a[s]
p=r+1
if(!(r<m))return A.a(l,r)
l[r]=o.charCodeAt(q>>>4&15)
r=p+1
if(!(p<m))return A.a(l,p)
l[p]=o.charCodeAt(q&15)}return A.bL(l,0,null)},
aP:function aP(a){this.a=a},
co:function co(){this.a=null},
fi:function fi(){},
fj:function fj(){},
hf:function hf(){},
hg:function hg(a,b,c,d,e){var _=this
_.y=a
_.a=b
_.b=c
_.c=null
_.d=d
_.e=0
_.f=e
_.r=0
_.w=!1},
kf:function kf(a,b){this.a=a
this.b=b},
hh:function hh(){},
hi:function hi(a,b,c,d,e,f){var _=this
_.y=a
_.z=b
_.a=c
_.b=d
_.c=null
_.d=e
_.e=0
_.f=f
_.r=0
_.w=!1},
hj:function hj(){},
hl:function hl(){},
hk:function hk(a,b,c,d,e,f){var _=this
_.y=a
_.z=b
_.a=c
_.b=d
_.c=null
_.d=e
_.e=0
_.f=f
_.r=0
_.w=!1},
bX:function bX(){},
bk:function bk(){},
cr:function cr(a){this.a=a},
d2:function d2(a,b,c){this.a=a
this.b=b
this.$ti=c},
e9:function e9(a,b){this.a=a
this.$ti=b},
ea:function ea(a,b){this.a=a
this.$ti=b},
cu:function cu(){},
bn:function bn(a,b,c,d){var _=this
_.c=a
_.d=b
_.e=null
_.a=c
_.b=d},
c4:function c4(a,b){this.a=a
this.b=b},
fL:function fL(a){this.a=a},
fH:function fH(a){var _=this
_.a=a
_.d=_.c=_.b=$},
fK:function fK(){var _=this
_.a=$
_.b=null
_.e=_.d=_.c=$},
eQ:function eQ(a){var _=this
_.a=0
_.b=$
_.c=!1
_.d=a},
iB(){var s=A.nC(0),r=new Uint8Array(4),q=t.S
q=new A.fO(s,r,B.A,8,A.d_(8,0,!1,q),A.d_(64,0,!1,q))
q.ag()
return q},
fO:function fO(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=$
_.d=c
_.e=d
_.f=e
_.r=f
_.w=$},
f3:function f3(a){var _=this
_.a=$
_.b=a
_.c=!1
_.d=$},
ib:function ib(a){this.a=a},
ia:function ia(a,b){this.a=a
this.b=b},
f8:function f8(a){var _=this
_.a=a
_.d=_.c=_.b=$},
fh:function fh(a){this.a=a
this.b=$},
nA(a,b){var s=new A.iA(new A.fH(new A.fK()),a)
s.c=s.i1(b)
return s},
iA:function iA(a,b){var _=this
_.a=a
_.b=b
_.d=_.c=$},
f5:function f5(){},
f6:function f6(){},
f7:function f7(){},
fA:function fA(){},
fP:function fP(){},
iw:function iw(){},
ix:function ix(){},
ka:function ka(a){this.a=a},
kb:function kb(){},
mE(a,b){b&=31
return(a&$.ag[b])<<b>>>0},
a5(a,b){b&=31
return(B.a.n(a,b)|A.mE(a,32-b))>>>0},
cS(a,b,c,d){b=J.du(B.d.gR(b),b.byteOffset,b.length)
b.$flags&2&&A.c(b,11)
b.setUint32(c,a,B.i===d)},
a0(a,b,c){a=J.du(B.d.gR(a),a.byteOffset,a.length)
return a.getUint32(b,B.i===c)},
nC(a){var s=new A.d3()
s.e1(a,null)
return s},
d3:function d3(){this.b=this.a=$},
hw(a){var s,r,q,p=B.a4.I(B.aV.jA(a)),o=p.length
if(o===0||o>512)throw A.b(B.bs)
s=$.af()
for(r=0;r<o;++r){q=p[r]
s=s.m(0,8).bV(0,A.d8(q))}return s},
hv(a){return A.t7(a)},
t7(a){var s=0,r=A.x(t.A),q,p=2,o=[],n,m,l,k,j,i,h,g,f,e
var $async$hv=A.y(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:if(!("subtle" in a)||!("generateKey" in A.p(a.subtle))||!("exportKey" in A.p(a.subtle)))throw A.b(B.z)
p=4
k=t.X
e=A
s=7
return A.j(A.J(A.p(A.p(a.subtle).generateKey({name:"RSASSA-PKCS1-v1_5",modulusLength:2048,publicExponent:new Uint8Array(A.T(A.i([1,0,1],t.t))),hash:"SHA-256"},!0,A.i(["sign","verify"],t.s))),k),$async$hv)
case 7:n=e.p(c)
e=A
s=8
return A.j(A.J(A.p(A.p(a.subtle).exportKey("jwk",A.p(n.privateKey))),k),$async$hv)
case 8:m=e.p(c)
k=A.hw(A.r(m.n))
j=A.hw(A.r(m.e))
i=new A.c4(k,j)
h=A.pV(A.oH(k,j,A.hw(A.r(m.d)),A.hw(A.r(m.p)),A.hw(A.r(m.q))),i)
A.oG(h.c,i)
q=h
s=1
break
p=2
s=6
break
case 4:p=3
f=o.pop()
l=A.a3(f)
k=A.b1("signing",null,A.l6(l))
throw A.b(k)
s=6
break
case 3:s=2
break
case 6:case 1:return A.v(q,r)
case 2:return A.u(o.at(-1),r)}})
return A.w($async$hv,r)},
v8(){var s,r=v.G,q=new A.lp(r)
if(typeof q=="function")A.d(A.K("Attempting to rewrap a JS function.",null))
s=function(a,b){return function(c){return a(b,c,arguments.length)}}(A.rO,q)
s[$.mL()]=q
r.onmessage=s
r.postMessage({kind:"ready",protocolVersion:3})},
aY(a,b,c,d,e){return A.t8(a,b,c,d,e)},
t8(a8,a9,b0,b1,b2){var s=0,r=A.x(t.A),q,p=2,o=[],n=[],m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7
var $async$aY=A.y(function(b4,b5){if(b4===1){o.push(b5)
s=p}for(;;)switch(s){case 0:a3=null
if(b2!=null)try{if(B.o.I(b2).length>65536)throw A.b(B.cu)
a3=A.na(t.d1.a(B.q.dC(b2,null)))}catch(b3){throw A.b(B.J)}b0.$1("openSigningDirectory")
s=3
return A.j(A.eM(a8),$async$aY)
case 3:m=b5
b1.$1(0.001)
b0.$1("openSigningLock")
a=t.m
s=4
return A.j(A.J(A.p(m.getFileHandle("identity.lock",{create:!0})),a),$async$aY)
case 4:a0=b5
if(!("createSyncAccessHandle" in a0))throw A.b(B.z)
b0.$1("acquireSigningLock")
s=5
return A.j(A.eL(a0),$async$aY)
case 5:l=b5
k=!1
p=6
b1.$1(0.002)
b0.$1("openSigningIdentity")
s=9
return A.j(A.J(A.p(m.getFileHandle("identity.json",{create:!0})),a),$async$aY)
case 9:j=b5
if(!("createWritable" in j))throw A.b(B.z)
b0.$1("readSigningIdentity")
s=10
return A.j(A.J(A.p(j.getFile()),a),$async$aY)
case 10:i=b5
h=A.A(i.size)
g=null
s=a3!=null?11:13
break
case 11:g=a3
s=12
break
case 13:s=J.L(h,0)?14:16
break
case 14:b1.$1(0.003)
b0.$1("generateSigningIdentity")
s=17
return A.j(A.hv(a9),$async$aY)
case 17:g=b5
b1.$1(0.004)
s=15
break
case 16:a1=h
if(typeof a1!=="number"){q=a1.bg()
n=[1]
s=7
break}if(a1>65536)throw A.b(B.J)
f=null
p=19
a7=A
s=22
return A.j(A.J(A.p(i.arrayBuffer()),t.h),$async$aY)
case 22:f=a7.lV(b5,0,null)
p=6
s=21
break
case 19:p=18
a4=o.pop()
e=A.a3(a4)
a=A.l6(e)
throw A.b(new A.bV("browser-opfs","readSigningIdentity",a))
s=21
break
case 18:s=6
break
case 21:try{g=A.na(t.d1.a(B.q.dC(B.R.bK(f),null)))}catch(b3){throw A.b(B.J)}case 15:case 12:s=a3!=null||J.L(h,0)?23:24
break
case 23:d=new Uint8Array(A.T(B.o.I(B.q.bt(g.aF(),null))))
b0.$1("writeSigningIdentity")
s=25
return A.j(A.J(A.p(j.createWritable()),a),$async$aY)
case 25:c=b5
p=27
a=t.X
s=30
return A.j(A.J(A.p(c.write(d)),a),$async$aY)
case 30:s=31
return A.j(A.J(A.p(c.close()),a),$async$aY)
case 31:p=6
s=29
break
case 27:p=26
a5=o.pop()
p=33
s=36
return A.j(A.J(A.p(c.abort()),t.X),$async$aY)
case 36:p=26
s=35
break
case 33:p=32
a6=o.pop()
s=35
break
case 32:s=26
break
case 35:throw a5
s=29
break
case 26:s=6
break
case 29:case 24:k=!0
a=g
q=a
n=[1]
s=7
break
n.push(8)
s=7
break
case 6:n=[2]
case 7:p=2
if(k)b0.$1("closeSigningLock")
try{l.close()}catch(b3){if(k)throw b3}s=n.pop()
break
case 8:case 1:return A.v(q,r)
case 2:return A.u(o.at(-1),r)}})
return A.w($async$aY,r)},
a_(a,b){return A.u4(a,b)},
u4(f1,f2){var s=0,r=A.x(t.H),q,p=2,o=[],n=[],m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,f0
var $async$a_=A.y(function(f4,f5){if(f4===1){o.push(f5)
s=p}for(;;)A:switch(s){case 0:d6={}
d7=null
d8=null
d9=null
e0=!1
e1=!1
e2=A.p(A.p(f1.navigator).storage)
e3=A.dh(f2.destination)!=null
e4=A.dh(f2.destination)
e5=e4==null?null:A.r(e4.name)
e6=e5==null?"browser-opfs":e5
d6.a=A.r(f2.operation)==="build"?0:65536
d6.b=null
d6.c="preparingSigning"
d6.d="checkBrowser"
m=null
l=null
k=null
j=null
i=new A.l1(d6)
h=new A.l0()
g=new A.l2(d6,h,f1)
p=4
if(!A.kw(f1.isSecureContext)||!("storage" in A.p(f1.navigator))||!("getDirectory" in e2))throw A.b(B.z)
try{l=A.r(A.p(f1.navigator).userAgent)}catch(f3){}try{k=A.r(A.p(f1.navigator).platform)}catch(f3){}s=7
return A.j(A.l7(e2),$async$a_)
case 7:m=f5
A.an(h)
e4=A.aJ("^job_[a-zA-Z0-9_]+$",!0)
c1=A.r(f2.jobId)
if(!e4.b.test(c1)||!B.b.G(A.i(["build","backup","restore"],t.s),A.r(f2.operation)))throw A.b(B.a_)
if(A.r(f2.operation)==="restore"&&A.kx(f2.signingBackup)==null)throw A.b(B.J)
s=A.r(f2.operation)==="build"?8:9
break
case 8:f=A.dh(f2.source)
if(f==null)throw A.b(B.y)
s=e3?10:11
break
case 10:e4=A.dh(f2.destination)
e4.toString
d9=new A.hO(e4,i,new A.eU())
j=d9.c
s=12
return A.j(d9.bf(),$async$a_)
case 12:case 11:e4=t.r.a(f2.levelBuffers)
if(e4==null)c2=null
else{e4=t.fS.b(e4)?e4:new A.by(e4,A.M(e4).h("by<1,aV>"))
e4=J.pJ(e4,0,new A.kV(),t.S)
c2=e4}e=c2==null?0:c2
d6.d="checkOutputSpace"
s=13
return A.j(A.le(e2,A.A(f.size),e),$async$a_)
case 13:d=f5
d6.a=d.b
d6.b=d.d
case 9:g.$2(0,"preparingSigning")
e4=A.p(f1.crypto)
c1=A.r(f2.operation)==="restore"?A.kx(f2.signingBackup):null
s=14
return A.j(A.aY(e2,e4,i,new A.kW(g),c1),$async$a_)
case 14:c=f5
A.an(h)
if(A.r(f2.operation)!=="build"){a1=A.bt(B.r.I(c.c).a)
e4=A.r(f2.operation)==="backup"?B.q.bt(c.aF(),null):null
f1.postMessage({kind:"done",fingerprint:a1,signingBackup:e4})
n=[1]
s=5
break}b=A.dh(f2.source)
if(b==null||!B.e.b7(A.r(b.name).toLowerCase(),".apk"))throw A.b(B.y)
e4=t.r
c1=e4.a(f2.levelPaths)
if(c1==null)c3=null
else c3=t.dy.b(c1)?c1:new A.by(c1,A.M(c1).h("by<1,m>"))
a=c3
e4=e4.a(f2.levelBuffers)
if(e4==null)c4=null
else c4=t.fS.b(e4)?e4:new A.by(e4,A.M(e4).h("by<1,aV>"))
a0=c4
e4=!0
if(a!=null)if(a0!=null)if(J.a6(a)===J.a6(a0)){e4=t.dE
e4=e4.a(f2.dex)==null||e4.a(f2.arm32)==null||e4.a(f2.arm64)==null||e4.a(f2.originalCertificate)==null}if(e4)throw A.b(B.a_)
a1=A.am(t.N,t.p)
a2=0
for(;;){e4=a2
c1=J.a6(a)
if(typeof e4!=="number"){q=e4.aH()
n=[1]
s=5
break A}if(!(e4<c1))break
J.dt(a1,J.b0(a,a2),J.b0(a0,a2))
e4=a2
if(typeof e4!=="number"){q=e4.v()
n=[1]
s=5
break A}a2=e4+1}a3=a1
a4=null
a5=null
s=e3?15:17
break
case 15:d8=new A.bj(A.i([],t.aK))
a5=d8
s=16
break
case 17:d6.d="openOutputDirectory"
s=18
return A.j(A.hy(e2),$async$a_)
case 18:a6=f5
a1=t.m
s=19
return A.j(A.J(A.p(a6.getDirectoryHandle(A.r(f2.jobId),{create:!0})),a1),$async$a_)
case 19:a7=f5
d6.d="createOutput"
s=20
return A.j(A.J(A.p(a7.getFileHandle("test.apk",{create:!0})),a1),$async$a_)
case 20:a4=f5
f0=A
s=21
return A.j(A.J(A.p(a4.createSyncAccessHandle()),a1),$async$a_)
case 21:d7=new f0.dy(f5,i,new A.eU())
j=d7.c
s=22
return A.j(d7.aZ(0,0),$async$a_)
case 22:a5=d7
case 16:a1=a5
e4=t.dE
c1=e4.a(f2.dex)
c1.toString
c5=e4.a(f2.arm32)
c5.toString
c6=e4.a(f2.arm64)
c6.toString
e4=e4.a(f2.originalCertificate)
e4.toString
s=23
return A.j(A.as(new A.dv(b,i),a1,new A.kX(d6,e2,h),c,h,a3,new A.kY(g,e3),new A.hM(c1,c5,c6,e4)),$async$a_)
case 23:a8=f5
A.an(h)
d6.c="finalizing"
s=e3?24:26
break
case 24:a1=d9
a1.toString
e4=d8
e4.toString
s=27
return A.j(a1.am(e4,new A.kZ(d6,h,f1),h,new A.l_(g)),$async$a_)
case 27:e0=!0
f1.postMessage({kind:"done",savedLocally:!0,outputName:A.r(A.dh(f2.destination).name),reportJson:B.q.bt(a8.aF(),null),fingerprint:A.bt(B.r.I(c.c).a)})
s=25
break
case 26:s=28
return A.j(d7.S(),$async$a_)
case 28:s=29
return A.j(d7.a1(),$async$a_)
case 29:d7=null
d6.d="readCompletedOutput"
s=30
return A.j(A.J(A.p(a4.getFile()),t.m),$async$a_)
case 30:a9=f5
d6.d="allocateOutputName"
s=31
return A.j(A.b7(e2,A.r(b.name)),$async$a_)
case 31:b0=f5
A.an(h)
f1.postMessage({kind:"done",output:a9,outputName:b0,reportJson:B.q.bt(a8.aF(),null),fingerprint:A.bt(B.r.I(c.c).a)})
e0=!0
case 25:n.push(6)
s=5
break
case 4:p=3
e7=o.pop()
b1=A.a3(e7)
b2=d6.c
b3=d6.d
a1=d7
if(a1!=null)a1.iZ()
a1=j
c7=a1==null?null:a1.gjb()
b4=c7==null?B.aR:c7
s=32
return A.j(A.dp(e2),$async$a_)
case 32:b5=f5
b6=A.l6(b1).ct(A.uB(b1,e6,b3,b2)).ct(b4)
a1=d9
a1=a1==null?null:a1.bq()
s=33
return A.j(a1 instanceof A.S?a1:A.h9(a1,t.H),$async$a_)
case 33:s=d7!=null?34:35
break
case 34:p=37
s=40
return A.j(d7.a1(),$async$a_)
case 40:p=3
s=39
break
case 37:p=36
e8=o.pop()
s=39
break
case 36:s=3
break
case 39:d7=null
case 35:s=!e3&&A.r(f2.operation)==="build"?41:42
break
case 41:s=43
return A.j(A.dq(e2,A.r(f2.jobId)),$async$a_)
case 43:e1=!0
case 42:s=44
return A.j(A.dp(e2),$async$a_)
case 44:b7=f5
a1=l
e4=k
c1=e3?"localFile":"browserStorage"
c5=m
c6=b7
c6=c6.gaX()==null?null:c6.gaX()===10737418240
if(c6==null){c6=b5
c6=c6.gaX()==null?null:c6.gaX()===10737418240}c8=d6.a
c8=c8>0?c8:null
c9=b7.gaX()
d0=d6.b
d1=b7.a
d2=b7.b
d3=b5.a
d4=b5.b
b8=b6.ct(A.eT(null,a1,c9,null,null,null,c6,e6,null,null,c1,c5,e4,null,d0,null,c8,null,b7.a,d3,d1,"after_cleanup",b7.b,d4,d2,null,null,null))
if(b1 instanceof A.eR)d5="cancelled"
else if(b1 instanceof A.X){a1=b1.a
d5=a1}else{if(b1 instanceof A.h)a1="invalidApk"
else{if(!A.v4(b1))a1=b1 instanceof A.bo&&b1.a==="OPFS write made no progress"
else a1=!0
if(a1)a1="storage"
else a1=b1 instanceof A.bV||B.eL.G(0,A.l6(b1).c)?"storageAccess":"operationFailed"}d5=a1}b9=d5
a1=b1 instanceof A.X&&b1.a==="missingLevelSlot"?b1.b:null
e4=B.q.bt(b8.aF(),null)
c1=d6.a
c1=c1>0?c1:null
f1.postMessage({kind:"error",errorCode:b9,detail:a1,diagnosticJson:e4,storageLocation:e6,storageOperation:b3,requiredBytes:c1})
n.push(6)
s=5
break
case 3:n=[2]
case 5:p=2
a1=d9
a1=a1==null?null:a1.bq()
e4=t.H
s=45
return A.j(a1 instanceof A.S?a1:A.h9(a1,e4),$async$a_)
case 45:p=47
a1=d7
a1=a1==null?null:a1.a1()
s=50
return A.j(a1 instanceof A.S?a1:A.h9(a1,e4),$async$a_)
case 50:p=2
s=49
break
case 47:p=46
e9=o.pop()
s=49
break
case 46:s=2
break
case 49:a1=d8
a1=a1==null?null:a1.a1()
s=51
return A.j(a1 instanceof A.S?a1:A.h9(a1,e4),$async$a_)
case 51:s=!e0&&!e1&&!e3&&A.r(f2.operation)==="build"?52:53
break
case 52:s=54
return A.j(A.dq(e2,A.r(f2.jobId)),$async$a_)
case 54:case 53:$.ht=!1
$.ku=null
$.hu=!1
$.eG=null
s=n.pop()
break
case 6:case 1:return A.v(q,r)
case 2:return A.u(o.at(-1),r)}})
return A.w($async$a_,r)},
lp:function lp(a){this.a=a},
l1:function l1(a){this.a=a},
l0:function l0(){},
l2:function l2(a,b,c){this.a=a
this.b=b
this.c=c},
kV:function kV(){},
kW:function kW(a){this.a=a},
kX:function kX(a,b,c){this.a=a
this.b=b
this.c=c},
kY:function kY(a,b){this.a=a
this.b=b},
l_:function l_(a){this.a=a},
kZ:function kZ(a,b,c){this.a=a
this.b=b
this.c=c},
p_(a){return v.mangledGlobalNames[a]},
qc(a,b,c,d,e,f){var s=a[b](c)
return s},
uN(a,b,c,d,e,f,g,h){var s,r,q,p,o=g-3*h
if(o<0||o>h)throw A.b(A.av("Stream split does not add up"))
for(s=0;s<4;++s){r=c[s]
q=d[s]
p=s===3?o:h
A.oK(a,b,r,q,e,f+s*h,p)}},
rM(){var s,r,q=new Uint8Array(2048)
for(s=1;s<2048;++s){r=B.a.gC(s)
if(!(s<2048))return A.a(q,s)
q[s]=r-1}return q},
ds(a){return B.a.gC(a)-1},
uU(a){var s=A.my(a.dR(a.gj(0)).fO(),1)
return s},
my(a,b){var s=A.rB(a,b)
return s},
rB(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=b&65535,e=b>>>16,d=a.length
for(s=d,r=0;s>0;){q=s<3800?s:3800
s-=q
p=r+q
o=p-8
for(;r<=o;f=g){if(!(r>=0&&r<d))return A.a(a,r)
f+=a[r]
n=r+1
if(!(n<d))return A.a(a,n)
m=f+a[n]
n=r+2
if(!(n<d))return A.a(a,n)
l=m+a[n]
n=r+3
if(!(n<d))return A.a(a,n)
k=l+a[n]
n=r+4
if(!(n<d))return A.a(a,n)
j=k+a[n]
n=r+5
if(!(n<d))return A.a(a,n)
i=j+a[n]
n=r+6
if(!(n<d))return A.a(a,n)
h=i+a[n]
n=r+7
if(!(n<d))return A.a(a,n)
g=h+a[n]
e=e+f+m+l+k+j+i+h+g
r+=8}for(;r<p;++r){if(!(r>=0&&r<d))return A.a(a,r)
f+=a[r]
e+=f}f=B.a.A(f,65521)
e=B.a.A(e,65521)}return(e<<16|f)>>>0},
mz(a,b){var s,r,q,p=a.length
if(p>=32)return A.rU(a,b)
b^=4294967295
for(s=p,r=0;s>=8;){q=r+1
if(!(r<p))return A.a(a,r)
b=B.p[(b^a[r])&255]^b>>>8
r=q+1
if(!(q<p))return A.a(a,q)
b=B.p[(b^a[q])&255]^b>>>8
q=r+1
if(!(r<p))return A.a(a,r)
b=B.p[(b^a[r])&255]^b>>>8
r=q+1
if(!(q<p))return A.a(a,q)
b=B.p[(b^a[q])&255]^b>>>8
q=r+1
if(!(r<p))return A.a(a,r)
b=B.p[(b^a[r])&255]^b>>>8
r=q+1
if(!(q<p))return A.a(a,q)
b=B.p[(b^a[q])&255]^b>>>8
q=r+1
if(!(r<p))return A.a(a,r)
b=B.p[(b^a[r])&255]^b>>>8
r=q+1
if(!(q<p))return A.a(a,q)
b=B.p[(b^a[q])&255]^b>>>8
s-=8}if(s>0)do{q=r+1
if(!(r<p))return A.a(a,r)
b=B.p[(b^a[r])&255]^b>>>8
if(--s,s>0){r=q
continue}else break}while(!0)
return(b^4294967295)>>>0},
rN(a){var s,r,q,p,o,n,m,l=new Uint32Array(8192)
for(s=0;s<256;++s){r=a[s]
if(!(s<8192))return A.a(l,s)
l[s]=r}for(q=1;q<32;++q)for(r=(q-1)*256,p=q*256,s=0;s<256;++s){o=r+s
if(!(o>=0&&o<8192))return A.a(l,o)
n=l[o]
o=p+s
m=l[n&255]
if(!(o<8192))return A.a(l,o)
l[o]=(n>>>8^m)>>>0}return l},
rU(c8,c9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7=$.oE
if(c7==null)c7=$.oE=A.rN(B.p)
s=c8.length
r=J.du(B.d.gR(c8),c8.byteOffset,s)
q=c9^4294967295
p=s-32
for(o=0;o<=p;){n=q^r.getUint32(o,!0)
m=r.getUint32(o+4,!0)
l=r.getUint32(o+8,!0)
k=r.getUint32(o+12,!0)
j=r.getUint32(o+16,!0)
i=r.getUint32(o+20,!0)
h=r.getUint32(o+24,!0)
g=r.getUint32(o+28,!0)
f=c7[7936+(n&255)]
e=c7[7680+(n>>>8&255)]
d=c7[7424+(n>>>16&255)]
c=7168+(n>>>24)
if(!(c<8192))return A.a(c7,c)
c=c7[c]
b=c7[6912+(m&255)]
a=c7[6656+(m>>>8&255)]
a0=c7[6400+(m>>>16&255)]
a1=6144+(m>>>24)
if(!(a1<8192))return A.a(c7,a1)
a1=c7[a1]
a2=c7[5888+(l&255)]
a3=c7[5632+(l>>>8&255)]
a4=c7[5376+(l>>>16&255)]
a5=5120+(l>>>24)
if(!(a5<8192))return A.a(c7,a5)
a5=c7[a5]
a6=c7[4864+(k&255)]
a7=c7[4608+(k>>>8&255)]
a8=c7[4352+(k>>>16&255)]
a9=4096+(k>>>24)
if(!(a9<8192))return A.a(c7,a9)
a9=c7[a9]
b0=c7[3840+(j&255)]
b1=c7[3584+(j>>>8&255)]
b2=c7[3328+(j>>>16&255)]
b3=3072+(j>>>24)
if(!(b3<8192))return A.a(c7,b3)
b3=c7[b3]
b4=c7[2816+(i&255)]
b5=c7[2560+(i>>>8&255)]
b6=c7[2304+(i>>>16&255)]
b7=2048+(i>>>24)
if(!(b7<8192))return A.a(c7,b7)
b7=c7[b7]
b8=c7[1792+(h&255)]
b9=c7[1536+(h>>>8&255)]
c0=c7[1280+(h>>>16&255)]
c1=1024+(h>>>24)
if(!(c1<8192))return A.a(c7,c1)
c1=c7[c1]
c2=c7[768+(g&255)]
c3=c7[512+(g>>>8&255)]
c4=c7[256+(g>>>16&255)]
c5=g>>>24
if(!(c5<8192))return A.a(c7,c5)
q=f^e^d^c^b^a^a0^a1^a2^a3^a4^a5^a6^a7^a8^a9^b0^b1^b2^b3^b4^b5^b6^b7^b8^b9^c0^c1^c2^c3^c4^c7[c5]
o+=32}for(;o<s;o=c6){c6=o+1
q=c7[(q^c8[o])&255]^q>>>8}return(q^4294967295)>>>0},
hz(a,b){var s,r,q,p,o,n,m,l
if(b<0)throw A.b(A.ba(b,"index",null))
s=B.b.gby(A.bw(a,"\\","/").split("/"))
if(B.e.b7(s.toLowerCase(),".apk"))s=B.e.a7(s,0,s.length-4)
r=A.aJ('[<>:"/\\\\|?*\\x00-\\x1f]',!0)
r=A.bw(s,r,"_")
q=A.aJ("[. ]+$",!0)
A.qu(0,0,r.length,"startIndex")
s=A.vm(r,q,"",0)
if(s.length===0)s="game"
p=b===0?"level_test_":"level_test_"+b+"_"
o=247-B.o.I(p).length-4
n=new A.bp("")
for(r=new A.fM(s),m=0;r.u();){l=A.Y(r.d)
m+=B.o.I(l).length
if(m>o)break
n.a+=l}return p+n.l(0)+".apk"},
vg(a,b){var s=b&31
return(a<<s|B.a.b3(a,32-s))>>>0},
uM(a,b){var s,r,q,p
if(a===0)return $.af()
s=b.length
if(s===1){if(0>=s)return A.a(b,0)
r=A.d8(b[0])}else{r=A.d8(0)
for(q=0;q<s;++q){p=s-q-1
if(!(p>=0))return A.a(b,p)
r=r.bV(0,A.d8(b[p]).m(0,8*q))}}s=r.J(0,$.af())
if(s!==0){s=r.gC(0)
p=$.al()
r=r.bU(0,p.m(0,s).al(0,p))}return r},
uP(a){var s,r,q,p,o,n=$.af(),m=a.J(0,n)
if(m===0)return new Uint8Array(A.T(A.i([0],t.t)))
if(a.J(0,n)>0){s=B.a.n(a.gC(0)+7,3)
n=a.ar(0,(s-1)*8)
m=$.py()
n=n.bU(0,m).J(0,m)
r=n===0?1:0}else{s=B.a.n(a.gC(0)+8,3)
r=0}q=s+r
p=new Uint8Array(q)
for(o=0;o<s;++o){n=q-o-1
m=a.bU(0,$.pv()).cD(0)
if(!(n>=0&&n<q))return A.a(p,n)
p[n]=m
a=a.ar(0,8)}return p}},B={}
var w=[A,J,B]
var $={}
A.lO.prototype={}
J.fq.prototype={
a4(a,b){return a===b},
gL(a){return A.e8(a)},
l(a){return"Instance of '"+A.fJ(a)+"'"},
gX(a){return A.bu(A.mp(this))}}
J.dR.prototype={
l(a){return String(a)},
bV(a,b){return b||a},
gL(a){return a?519018:218159},
gX(a){return A.bu(t.y)},
$iP:1,
$it:1}
J.dT.prototype={
a4(a,b){return null==b},
l(a){return"null"},
gL(a){return 0},
$iP:1}
J.dV.prototype={$ia1:1}
J.c0.prototype={
gL(a){return 0},
gX(a){return B.eT},
l(a){return String(a)}}
J.fI.prototype={}
J.c7.prototype={}
J.bC.prototype={
l(a){var s=a[$.p4()]
if(s==null)s=a[$.mL()]
if(s==null)return this.h6(a)
return"JavaScript function for "+J.bT(s)},
$icp:1}
J.cY.prototype={
gL(a){return 0},
l(a){return String(a)}}
J.cZ.prototype={
gL(a){return 0},
l(a){return String(a)}}
J.H.prototype={
k(a,b){A.M(a).c.a(b)
a.$flags&1&&A.c(a,29)
a.push(b)},
dH(a,b,c){var s
A.M(a).c.a(c)
a.$flags&1&&A.c(a,"insert",2)
s=a.length
if(b>s)throw A.b(A.nB(b,null))
a.splice(b,0,c)},
b6(a,b){var s
A.M(a).h("l<1>").a(b)
a.$flags&1&&A.c(a,"addAll",2)
if(Array.isArray(b)){this.hk(a,b)
return}for(s=J.bx(b);s.u();)a.push(s.gD())},
hk(a,b){var s,r
t.gn.a(b)
s=b.length
if(s===0)return
if(a===b)throw A.b(A.az(a))
for(r=0;r<s;++r)a.push(b[r])},
bJ(a){a.$flags&1&&A.c(a,"clear","clear")
a.length=0},
fA(a,b){var s,r=A.d_(a.length,"",!1,t.N)
for(s=0;s<a.length;++s)this.i(r,s,A.G(a[s]))
return r.join(b)},
bx(a){return this.fA(a,"")},
dU(a,b){return A.cx(a,0,A.eN(b,"count",t.S),A.M(a).c)},
aJ(a,b){return A.cx(a,b,null,A.M(a).c)},
bw(a,b,c,d){var s,r,q
d.a(b)
A.M(a).P(d).h("1(1,2)").a(c)
s=a.length
for(r=b,q=0;q<s;++q){r=c.$2(r,a[q])
if(a.length!==s)throw A.b(A.az(a))}return r},
a2(a,b){if(!(b>=0&&b<a.length))return A.a(a,b)
return a[b]},
gaS(a){if(a.length>0)return a[0]
throw A.b(A.bZ())},
gby(a){var s=a.length
if(s>0)return a[s-1]
throw A.b(A.bZ())},
gak(a){var s=a.length
if(s===1){if(0>=s)return A.a(a,0)
return a[0]}if(s===0)throw A.b(A.bZ())
throw A.b(A.lN())},
fK(a,b,c){a.$flags&1&&A.c(a,18)
A.aE(b,c,a.length)
a.splice(b,c-b)},
F(a,b,c,d,e){var s,r,q,p,o
A.M(a).h("l<1>").a(d)
a.$flags&2&&A.c(a,5)
A.aE(b,c,a.length)
s=c-b
if(s===0)return
A.aD(e,"skipCount")
if(t.j.b(d)){r=d
q=e}else{r=J.hH(d,e).bz(0,!1)
q=0}p=J.bh(r)
if(q+s>p.gj(r))throw A.b(A.nm())
if(q<b)for(o=s-1;o>=0;--o)a[b+o]=p.t(r,q+o)
else for(o=0;o<s;++o)a[b+o]=p.t(r,q+o)},
H(a,b,c,d){return this.F(a,b,c,d,0)},
O(a,b,c,d){var s,r,q=A.M(a)
q.h("1?").a(d)
a.$flags&2&&A.c(a,"fillRange")
A.aE(b,c,a.length)
s=d==null?q.c.a(d):d
for(r=b;r<c;++r)a[r]=s},
cC(a,b,c,d){var s,r,q,p,o,n,m=this
A.M(a).h("l<1>").a(d)
a.$flags&1&&A.c(a,"replaceRange","remove from or add to")
A.aE(b,c,a.length)
if(!t.O.b(d))d=J.pQ(d)
s=c-b
r=J.a6(d)
q=b+r
p=a.length
if(s>=r){o=s-r
n=p-o
m.H(a,b,q,d)
if(o!==0){m.F(a,q,n,a,c)
m.sj(a,n)}}else{n=p+(r-s)
a.length=n
m.F(a,q,n,a,c)
m.H(a,b,q,d)}},
bI(a,b){var s,r
A.M(a).h("t(1)").a(b)
s=a.length
for(r=0;r<s;++r){if(b.$1(a[r]))return!0
if(a.length!==s)throw A.b(A.az(a))}return!1},
ck(a,b){var s,r
A.M(a).h("t(1)").a(b)
s=a.length
for(r=0;r<s;++r){if(!b.$1(a[r]))return!1
if(a.length!==s)throw A.b(A.az(a))}return!0},
bh(a,b){var s,r,q,p,o,n=A.M(a)
n.h("f(1,1)?").a(b)
a.$flags&2&&A.c(a,"sort")
s=a.length
if(s<2)return
if(b==null)b=J.tf()
if(s===2){r=a[0]
q=a[1]
n=b.$2(r,q)
if(typeof n!=="number")return n.bg()
if(n>0){a[0]=q
a[1]=r}return}p=0
if(n.c.b(null))for(o=0;o<a.length;++o)if(a[o]===void 0){a[o]=null;++p}a.sort(A.dm(b,2))
if(p>0)this.iA(a,p)},
iA(a,b){var s,r=a.length
for(;s=r-1,r>0;r=s)if(a[s]===null){a[s]=void 0;--b
if(b===0)break}},
G(a,b){var s
for(s=0;s<a.length;++s)if(J.L(a[s],b))return!0
return!1},
gT(a){return a.length===0},
gaT(a){return a.length!==0},
l(a){return A.ih(a,"[","]")},
bz(a,b){var s=A.i(a.slice(0),A.M(a))
return s},
fN(a){return this.bz(a,!0)},
gE(a){return new J.cl(a,a.length,A.M(a).h("cl<1>"))},
gL(a){return A.e8(a)},
gj(a){return a.length},
sj(a,b){a.$flags&1&&A.c(a,"set length","change the length of")
if(b<0)throw A.b(A.ad(b,0,null,"newLength",null))
if(b>a.length)A.M(a).c.a(null)
a.length=b},
t(a,b){if(!(b>=0&&b<a.length))throw A.b(A.lc(a,b))
return a[b]},
i(a,b,c){A.M(a).c.a(c)
a.$flags&2&&A.c(a)
if(!(b>=0&&b<a.length))throw A.b(A.lc(a,b))
a[b]=c},
gX(a){return A.bu(A.M(a))},
$iat:1,
$io:1,
$il:1,
$in:1}
J.fr.prototype={
jP(a){var s,r,q
if(!Array.isArray(a))return null
s=a.$flags|0
if((s&4)!==0)r="const, "
else if((s&2)!==0)r="unmodifiable, "
else r=(s&1)!==0?"fixed, ":""
q="Instance of '"+A.fJ(a)+"'"
if(r==="")return q
return q+" ("+r+"length: "+a.length+")"}}
J.ij.prototype={}
J.cl.prototype={
gD(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s,r=this,q=r.a,p=q.length
if(r.b!==p){q=A.W(q)
throw A.b(q)}s=r.c
if(s>=p){r.d=null
return!1}r.d=q[s]
r.c=s+1
return!0},
$iN:1}
J.cq.prototype={
J(a,b){var s
A.oi(b)
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){s=this.gdK(b)
if(this.gdK(a)===s)return 0
if(this.gdK(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
gdK(a){return a===0?1/a<0:a<0},
cD(a){var s
if(a>=-2147483648&&a<=2147483647)return a|0
if(isFinite(a)){s=a<0?Math.ceil(a):Math.floor(a)
return s+0}throw A.b(A.br(""+a+".toInt()"))},
j_(a){var s,r
if(a>=0){if(a<=2147483647){s=a|0
return a===s?s:s+1}}else if(a>=-2147483648)return a|0
r=Math.ceil(a)
if(isFinite(r))return r
throw A.b(A.br(""+a+".ceil()"))},
jo(a){var s,r
if(a>=0){if(a<=2147483647)return a|0}else if(a>=-2147483648){s=a|0
return a===s?s:s-1}r=Math.floor(a)
if(isFinite(r))return r
throw A.b(A.br(""+a+".floor()"))},
ah(a,b){var s,r,q,p,o
if(b<2||b>36)throw A.b(A.ad(b,2,36,"radix",null))
s=a.toString(b)
r=s.length
q=r-1
if(!(q>=0))return A.a(s,q)
if(s.charCodeAt(q)!==41)return s
p=/^([\da-z]+)(?:\.([\da-z]+))?\(e\+(\d+)\)$/.exec(s)
if(p==null)A.d(A.br("Unexpected toString result: "+s))
r=p.length
if(1>=r)return A.a(p,1)
s=p[1]
if(3>=r)return A.a(p,3)
o=+p[3]
r=p[2]
if(r!=null){s+=r
o-=r.length}return s+B.e.U("0",o)},
l(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gL(a){var s,r,q,p,o=a|0
if(a===o)return o&536870911
s=Math.abs(a)
r=Math.log(s)/0.6931471805599453|0
q=Math.pow(2,r)
p=s<1?s/q:q/s
return((p*9007199254740992|0)+(p*3542243181176521|0))*599197+r*1259&536870911},
A(a,b){var s=a%b
if(s===0)return 0
if(s>0)return s
if(b<0)return s-b
else return s+b},
V(a,b){if((a|0)===a)if(b>=1||b<-1)return a/b|0
return this.fb(a,b)},
q(a,b){return(a|0)===a?a/b|0:this.fb(a,b)},
fb(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw A.b(A.br("Result of truncating division is "+A.G(s)+": "+A.G(a)+" ~/ "+b))},
m(a,b){if(b<0)throw A.b(A.cf(b))
return b>31?0:a<<b>>>0},
B(a,b){return b>31?0:a<<b>>>0},
ar(a,b){var s
if(b<0)throw A.b(A.cf(b))
if(a>0)s=this.bb(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
n(a,b){var s
if(a>0)s=this.bb(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
b3(a,b){if(0>b)throw A.b(A.cf(b))
return this.bb(a,b)},
bb(a,b){return b>31?0:a>>>b},
aj(a,b){if(b<0)throw A.b(A.cf(b))
return this.bo(a,b)},
bo(a,b){if(b>31)return 0
return a>>>b},
bg(a,b){return a>b},
aG(a,b){return a>=b},
gX(a){return A.bu(t.o)},
$iaI:1,
$iB:1,
$iaN:1}
J.dS.prototype={
gC(a){var s,r=a<0?-a-1:a,q=r
for(s=32;q>=4294967296;){q=this.q(q,4294967296)
s+=32}return s-Math.clz32(q)},
gX(a){return A.bu(t.S)},
$iP:1,
$if:1}
J.fs.prototype={
gX(a){return A.bu(t.i)},
$iP:1}
J.bB.prototype={
dv(a,b,c){var s=b.length
if(c>s)throw A.b(A.ad(c,0,s,null,null))
return new A.hn(b,a,c)},
fh(a,b){return this.dv(a,b,0)},
v(a,b){return a+b},
b7(a,b){var s,r
A.r(b)
s=b.length
r=a.length
if(s>r)return!1
return b===this.bB(a,r-s)},
cC(a,b,c,d){var s=A.aE(b,c,a.length)
return A.oY(a,b,s,d)},
ac(a,b){var s=b.length
if(s>a.length)return!1
return b===a.substring(0,s)},
a7(a,b,c){return a.substring(b,A.aE(b,c,a.length))},
bB(a,b){return this.a7(a,b,null)},
fP(a){var s,r,q,p=a.trim(),o=p.length
if(o===0)return p
if(0>=o)return A.a(p,0)
if(p.charCodeAt(0)===133){s=J.qd(p,1)
if(s===o)return""}else s=0
r=o-1
if(!(r>=0))return A.a(p,r)
q=p.charCodeAt(r)===133?J.qe(p,r):o
if(s===0&&q===o)return p
return p.substring(s,q)},
U(a,b){var s,r
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw A.b(B.b4)
for(s=a,r="";;){if((b&1)===1)r=s+r
b=b>>>1
if(b===0)break
s+=s}return r},
dQ(a,b,c){var s=b-a.length
if(s<=0)return a
return this.U(c,s)+a},
G(a,b){return A.vi(a,b,0)},
J(a,b){var s
A.r(b)
if(a===b)s=0
else s=a<b?-1:1
return s},
l(a){return a},
gL(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q){r=r+a.charCodeAt(q)&536870911
r=r+((r&524287)<<10)&536870911
r^=r>>6}r=r+((r&67108863)<<3)&536870911
r^=r>>11
return r+((r&16383)<<15)&536870911},
gX(a){return A.bu(t.N)},
gj(a){return a.length},
$iat:1,
$iP:1,
$iaI:1,
$iiv:1,
$im:1}
A.cA.prototype={
k(a,b){var s
t.L.a(b)
s=t.p.b(b)?b:new Uint8Array(A.T(b))
B.b.k(this.b,s)
this.a=this.a+s.length},
c9(a){var s=new Uint8Array(1)
s[0]=a
B.b.k(this.b,s);++this.a},
bP(){var s,r,q,p,o,n,m,l=this,k=l.a
if(k===0)return $.pl()
s=l.b
r=s.length
if(r===1){if(0>=r)return A.a(s,0)
q=s[0]
l.a=0
B.b.bJ(s)
return q}q=new Uint8Array(k)
for(p=0,o=0;o<s.length;s.length===r||(0,A.W)(s),++o,p=m){n=s[o]
m=p+n.length
B.d.H(q,p,m,n)}l.a=0
B.b.bJ(s)
return q},
gj(a){return this.a}}
A.cb.prototype={
gE(a){return new A.dH(J.bx(this.gb4()),A.q(this).h("dH<1,2>"))},
gj(a){return J.a6(this.gb4())},
gT(a){return J.n5(this.gb4())},
gaT(a){return J.pK(this.gb4())},
aJ(a,b){var s=A.q(this)
return A.nh(J.hH(this.gb4(),b),s.c,s.y[1])},
a2(a,b){return A.q(this).y[1].a(J.hG(this.gb4(),b))},
l(a){return J.bT(this.gb4())}}
A.dH.prototype={
u(){return this.a.u()},
gD(){return this.$ti.y[1].a(this.a.gD())},
$iN:1}
A.cm.prototype={
gb4(){return this.a}}
A.en.prototype={$io:1}
A.el.prototype={
t(a,b){return this.$ti.y[1].a(J.b0(this.a,b))},
i(a,b,c){var s=this.$ti
J.dt(this.a,b,s.c.a(s.y[1].a(c)))},
F(a,b,c,d,e){var s=this.$ti
J.pN(this.a,b,c,A.nh(s.h("l<2>").a(d),s.y[1],s.c),e)},
H(a,b,c,d){return this.F(0,b,c,d,0)},
$io:1,
$in:1}
A.by.prototype={
gb4(){return this.a}}
A.c_.prototype={
l(a){return"LateInitializationError: "+this.a}}
A.fc.prototype={
gj(a){return this.a.length},
t(a,b){var s=this.a
if(!(b>=0&&b<s.length))return A.a(s,b)
return s.charCodeAt(b)}}
A.iC.prototype={}
A.o.prototype={}
A.ac.prototype={
gE(a){var s=this
return new A.bG(s,s.gj(s),A.q(s).h("bG<ac.E>"))},
gT(a){return this.gj(this)===0},
bx(a){var s,r,q=this,p=q.gj(q)
for(s=0,r="";s<p;++s){r+=A.G(q.a2(0,s))
if(p!==q.gj(q))throw A.b(A.az(q))}return r.charCodeAt(0)==0?r:r},
fC(a,b,c){var s=A.q(this)
return new A.aC(this,s.P(c).h("1(ac.E)").a(b),s.h("@<ac.E>").P(c).h("aC<1,2>"))},
aJ(a,b){return A.cx(this,b,null,A.q(this).h("ac.E"))},
dU(a,b){return A.cx(this,0,A.eN(b,"count",t.S),A.q(this).h("ac.E"))},
jO(a){var s,r=this,q=A.qh(A.q(r).h("ac.E"))
for(s=0;s<r.gj(r);++s)q.k(0,r.a2(0,s))
return q}}
A.cw.prototype={
hd(a,b,c,d){var s,r=this.b
A.aD(r,"start")
s=this.c
if(s!=null){A.aD(s,"end")
if(r>s)throw A.b(A.ad(r,0,s,"start",null))}},
ghQ(){var s=J.a6(this.a),r=this.c
if(r==null||r>s)return s
return r},
giL(){var s=J.a6(this.a),r=this.b
if(r>s)return s
return r},
gj(a){var s,r=J.a6(this.a),q=this.b
if(q>=r)return 0
s=this.c
if(s==null||s>=r)return r-q
return s-q},
a2(a,b){var s=this,r=s.giL()+b
if(b<0||r>=s.ghQ())throw A.b(A.ig(b,s.gj(0),s,"index"))
return J.hG(s.a,r)},
aJ(a,b){var s,r,q=this
A.aD(b,"count")
s=q.b+b
r=q.c
if(r!=null&&s>=r)return new A.dL(q.$ti.h("dL<1>"))
return A.cx(q.a,s,r,q.$ti.c)},
bz(a,b){var s,r,q,p=this,o=p.b,n=p.a,m=J.bh(n),l=m.gj(n),k=p.c
if(k!=null&&k<l)l=k
s=l-o
if(s<=0){n=p.$ti.c
return b?J.nn(0,n):J.ii(0,n)}r=A.d_(s,m.a2(n,o),b,p.$ti.c)
for(q=1;q<s;++q){B.b.i(r,q,m.a2(n,o+q))
if(m.gj(n)<l)throw A.b(A.az(p))}return r}}
A.bG.prototype={
gD(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s,r=this,q=r.a,p=J.bh(q),o=p.gj(q)
if(r.b!==o)throw A.b(A.az(q))
s=r.c
if(s>=o){r.d=null
return!1}r.d=p.a2(q,s);++r.c
return!0},
$iN:1}
A.bH.prototype={
gE(a){return new A.e_(J.bx(this.a),this.b,A.q(this).h("e_<1,2>"))},
gj(a){return J.a6(this.a)},
gT(a){return J.n5(this.a)},
a2(a,b){return this.b.$1(J.hG(this.a,b))}}
A.dK.prototype={$io:1}
A.e_.prototype={
u(){var s=this,r=s.b
if(r.u()){s.a=s.c.$1(r.gD())
return!0}s.a=null
return!1},
gD(){var s=this.a
return s==null?this.$ti.y[1].a(s):s},
$iN:1}
A.aC.prototype={
gj(a){return J.a6(this.a)},
a2(a,b){return this.b.$1(J.hG(this.a,b))}}
A.ae.prototype={
gE(a){return new A.cy(J.bx(this.a),this.b,this.$ti.h("cy<1>"))}}
A.cy.prototype={
u(){var s,r
for(s=this.a,r=this.b;s.u();)if(r.$1(s.gD()))return!0
return!1},
gD(){return this.a.gD()},
$iN:1}
A.dO.prototype={
gE(a){return new A.dP(J.bx(this.a),this.b,B.a5,this.$ti.h("dP<1,2>"))}}
A.dP.prototype={
gD(){var s=this.d
return s==null?this.$ti.y[1].a(s):s},
u(){var s,r,q=this,p=q.c
if(p==null)return!1
for(s=q.a,r=q.b;!p.u();){q.d=null
if(s.u()){q.c=null
p=J.bx(r.$1(s.gD()))
q.c=p}else return!1}q.d=q.c.gD()
return!0},
$iN:1}
A.bK.prototype={
aJ(a,b){A.i7(b,"count",t.S)
A.aD(b,"count")
return new A.bK(this.a,this.b+b,A.q(this).h("bK<1>"))},
gE(a){var s=this.a
return new A.ee(s.gE(s),this.b,A.q(this).h("ee<1>"))}}
A.cW.prototype={
gj(a){var s=this.a,r=s.gj(s)-this.b
if(r>=0)return r
return 0},
aJ(a,b){A.i7(b,"count",t.S)
A.aD(b,"count")
return new A.cW(this.a,this.b+b,this.$ti)},
$io:1}
A.ee.prototype={
u(){var s,r
for(s=this.a,r=0;r<this.b;++r)s.u()
this.b=0
return s.u()},
gD(){return this.a.gD()},
$iN:1}
A.dL.prototype={
gE(a){return B.a5},
gT(a){return!0},
gj(a){return 0},
a2(a,b){throw A.b(A.ad(b,0,0,"index",null))},
aJ(a,b){A.aD(b,"count")
return this}}
A.dM.prototype={
u(){return!1},
gD(){throw A.b(A.bZ())},
$iN:1}
A.aA.prototype={}
A.c8.prototype={
i(a,b,c){A.q(this).h("c8.E").a(c)
throw A.b(A.br("Cannot modify an unmodifiable list"))},
F(a,b,c,d,e){A.q(this).h("l<c8.E>").a(d)
throw A.b(A.br("Cannot modify an unmodifiable list"))},
H(a,b,c,d){return this.F(0,b,c,d,0)}}
A.d4.prototype={}
A.c5.prototype={
gj(a){return J.a6(this.a)},
a2(a,b){var s=this.a,r=J.bh(s)
return r.a2(s,r.gj(s)-1-b)}}
A.eE.prototype={}
A.a2.prototype={$r:"+(1,2)",$s:1}
A.bQ.prototype={$r:"+mode,size(1,2)",$s:2}
A.cK.prototype={$r:"+(1,2,3)",$s:3}
A.df.prototype={$r:"+(1,2,3,4)",$s:4}
A.dI.prototype={
gT(a){return this.gj(this)===0},
l(a){return A.lT(this)},
gcj(){return new A.cc(this.jm(),A.q(this).h("cc<aB<1,2>>"))},
jm(){var s=this
return function(){var r=0,q=1,p=[],o,n,m,l,k
return function $async$gcj(a,b,c){if(b===1){p.push(c)
r=q}for(;;)switch(r){case 0:o=s.gaU(),o=o.gE(o),n=A.q(s),m=n.y[1],n=n.h("aB<1,2>")
case 2:if(!o.u()){r=3
break}l=o.gD()
k=s.t(0,l)
r=4
return a.b=new A.aB(l,k==null?m.a(k):k,n),1
case 4:r=2
break
case 3:return 0
case 1:return a.c=p.at(-1),3}}}},
$ibb:1}
A.bz.prototype={
gj(a){return this.b.length},
geK(){var s=this.$keys
if(s==null){s=Object.keys(this.a)
this.$keys=s}return s},
ae(a){if(typeof a!="string")return!1
if("__proto__"===a)return!1
return this.a.hasOwnProperty(a)},
t(a,b){if(!this.ae(b))return null
return this.b[this.a[b]]},
bc(a,b){var s,r,q,p
this.$ti.h("~(1,2)").a(b)
s=this.geK()
r=this.b
for(q=s.length,p=0;p<q;++p)b.$2(s[p],r[p])},
gaU(){return new A.eo(this.geK(),this.$ti.h("eo<1>"))}}
A.eo.prototype={
gj(a){return this.a.length},
gT(a){return 0===this.a.length},
gaT(a){return 0!==this.a.length},
gE(a){var s=this.a
return new A.cE(s,s.length,this.$ti.h("cE<1>"))}}
A.cE.prototype={
gD(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s=this,r=s.c
if(r>=s.b){s.d=null
return!1}s.d=s.a[r]
s.c=r+1
return!0},
$iN:1}
A.dJ.prototype={}
A.cn.prototype={
gj(a){return this.b},
gT(a){return this.b===0},
gaT(a){return this.b!==0},
gE(a){var s,r=this,q=r.$keys
if(q==null){q=Object.keys(r.a)
r.$keys=q}s=q
return new A.cE(s,s.length,r.$ti.h("cE<1>"))},
G(a,b){if(typeof b!="string")return!1
if("__proto__"===b)return!1
return this.a.hasOwnProperty(b)}}
A.iy.prototype={
$0(){return B.w.jo(1000*this.a.now())},
$S:4}
A.ec.prototype={}
A.iF.prototype={
aO(a){var s,r,q=this,p=new RegExp(q.a).exec(a)
if(p==null)return null
s=Object.create(null)
r=q.b
if(r!==-1)s.arguments=p[r+1]
r=q.c
if(r!==-1)s.argumentsExpr=p[r+1]
r=q.d
if(r!==-1)s.expr=p[r+1]
r=q.e
if(r!==-1)s.method=p[r+1]
r=q.f
if(r!==-1)s.receiver=p[r+1]
return s}}
A.e6.prototype={
l(a){return"Null check operator used on a null value"}}
A.ft.prototype={
l(a){var s,r=this,q="NoSuchMethodError: method not found: '",p=r.b
if(p==null)return"NoSuchMethodError: "+r.a
s=r.c
if(s==null)return q+p+"' ("+r.a+")"
return q+p+"' on '"+s+"' ("+r.a+")"}}
A.fU.prototype={
l(a){var s=this.a
return s.length===0?"Error":"Error: "+s}}
A.it.prototype={
l(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.dN.prototype={}
A.ex.prototype={
l(a){var s,r=this.b
if(r!=null)return r
r=this.a
s=r!==null&&typeof r==="object"?r.stack:null
return this.b=s==null?"":s},
$ic6:1}
A.bY.prototype={
l(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+A.p0(r==null?"unknown":r)+"'"},
gX(a){var s=A.mw(this)
return A.bu(s==null?A.aM(this):s)},
$icp:1,
gjW(){return this},
$C:"$1",
$R:1,
$D:null}
A.fa.prototype={$C:"$0",$R:0}
A.fb.prototype={$C:"$2",$R:2}
A.fS.prototype={}
A.fQ.prototype={
l(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+A.p0(s)+"'"}}
A.cV.prototype={
a4(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.cV))return!1
return this.$_target===b.$_target&&this.a===b.a},
gL(a){return(A.mD(this.a)^A.e8(this.$_target))>>>0},
l(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.fJ(this.a)+"'")}}
A.fN.prototype={
l(a){return"RuntimeError: "+this.a}}
A.bD.prototype={
gj(a){return this.a},
gT(a){return this.a===0},
gaU(){return new A.aR(this,A.q(this).h("aR<1>"))},
gcj(){return new A.a8(this,A.q(this).h("a8<1,2>"))},
ae(a){var s,r
if(typeof a=="string"){s=this.b
if(s==null)return!1
return s[a]!=null}else if(typeof a=="number"&&(a&0x3fffffff)===a){r=this.c
if(r==null)return!1
return r[a]!=null}else return this.jt(a)},
jt(a){var s=this.d
if(s==null)return!1
return this.dI(this.eD(s,a),a)>=0},
b6(a,b){A.q(this).h("bb<1,2>").a(b).bc(0,new A.ik(this))},
t(a,b){var s,r,q,p,o=null
if(typeof b=="string"){s=this.b
if(s==null)return o
r=s[b]
q=r==null?o:r.b
return q}else if(typeof b=="number"&&(b&0x3fffffff)===b){p=this.c
if(p==null)return o
r=p[b]
q=r==null?o:r.b
return q}else return this.ju(b)},
ju(a){var s,r,q=this.d
if(q==null)return null
s=this.eD(q,a)
r=this.dI(s,a)
if(r<0)return null
return s[r].b},
i(a,b,c){var s,r,q=this,p=A.q(q)
p.c.a(b)
p.y[1].a(c)
if(typeof b=="string"){s=q.b
q.e9(s==null?q.b=q.da():s,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){r=q.c
q.e9(r==null?q.c=q.da():r,b,c)}else q.jv(b,c)},
jv(a,b){var s,r,q,p,o=this,n=A.q(o)
n.c.a(a)
n.y[1].a(b)
s=o.d
if(s==null)s=o.d=o.da()
r=o.fu(a)
q=s[r]
if(q==null)s[r]=[o.dc(a,b)]
else{p=o.dI(q,a)
if(p>=0)q[p].b=b
else q.push(o.dc(a,b))}},
fI(a,b){var s,r,q=this,p=A.q(q)
p.c.a(a)
p.h("2()").a(b)
if(q.ae(a)){s=q.t(0,a)
return s==null?p.y[1].a(s):s}r=b.$0()
q.i(0,a,r)
return r},
fJ(a,b){var s=this.iz(this.b,b)
return s},
bJ(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.d9()}},
bc(a,b){var s,r,q=this
A.q(q).h("~(1,2)").a(b)
s=q.e
r=q.r
while(s!=null){b.$2(s.a,s.b)
if(r!==q.r)throw A.b(A.az(q))
s=s.c}},
e9(a,b,c){var s,r=A.q(this)
r.c.a(b)
r.y[1].a(c)
s=a[b]
if(s==null)a[b]=this.dc(b,c)
else s.b=c},
iz(a,b){var s
if(a==null)return null
s=a[b]
if(s==null)return null
this.iP(s)
delete a[b]
return s.b},
d9(){this.r=this.r+1&1073741823},
dc(a,b){var s=this,r=A.q(s),q=new A.im(r.c.a(a),r.y[1].a(b))
if(s.e==null)s.e=s.f=q
else{r=s.f
r.toString
q.d=r
s.f=r.c=q}++s.a
s.d9()
return q},
iP(a){var s=this,r=a.d,q=a.c
if(r==null)s.e=q
else r.c=q
if(q==null)s.f=r
else q.d=r;--s.a
s.d9()},
fu(a){return J.bi(a)&1073741823},
eD(a,b){return a[this.fu(b)]},
dI(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.L(a[r].a,b))return r
return-1},
l(a){return A.lT(this)},
da(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
$ins:1}
A.ik.prototype={
$2(a,b){var s=this.a,r=A.q(s)
s.i(0,r.c.a(a),r.y[1].a(b))},
$S(){return A.q(this.a).h("~(1,2)")}}
A.im.prototype={}
A.aR.prototype={
gj(a){return this.a.a},
gT(a){return this.a.a===0},
gE(a){var s=this.a
return new A.bE(s,s.r,s.e,this.$ti.h("bE<1>"))}}
A.bE.prototype={
gD(){return this.d},
u(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.az(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.a
r.c=s.c
return!0}},
$iN:1}
A.dZ.prototype={
gj(a){return this.a.a},
gT(a){return this.a.a===0},
gE(a){var s=this.a
return new A.bF(s,s.r,s.e,this.$ti.h("bF<1>"))}}
A.bF.prototype={
gD(){return this.d},
u(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.az(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.b
r.c=s.c
return!0}},
$iN:1}
A.a8.prototype={
gj(a){return this.a.a},
gT(a){return this.a.a===0},
gE(a){var s=this.a
return new A.dY(s,s.r,s.e,this.$ti.h("dY<1,2>"))}}
A.dY.prototype={
gD(){var s=this.d
s.toString
return s},
u(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.b(A.az(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=new A.aB(s.a,s.b,r.$ti.h("aB<1,2>"))
r.c=s.c
return!0}},
$iN:1}
A.lj.prototype={
$1(a){return this.a(a)},
$S:11}
A.lk.prototype={
$2(a,b){return this.a(a,b)},
$S:41}
A.ll.prototype={
$1(a){return this.a(A.r(a))},
$S:28}
A.b4.prototype={
gX(a){return A.bu(this.eE())},
eE(){return A.uR(this.$r,this.c2())},
l(a){return this.fd(!1)},
fd(a){var s,r,q,p,o,n=this.hU(),m=this.c2(),l=(a?"Record ":"")+"("
for(s=n.length,r="",q=0;q<s;++q,r=", "){l+=r
p=n[q]
if(typeof p=="string")l=l+p+": "
if(!(q<m.length))return A.a(m,q)
o=m[q]
l=a?l+A.nx(o):l+A.G(o)}l+=")"
return l.charCodeAt(0)==0?l:l},
hU(){var s,r=this.$s
while($.kg.length<=r)B.b.k($.kg,null)
s=$.kg[r]
if(s==null){s=this.hy()
B.b.i($.kg,r,s)}return s},
hy(){var s,r,q,p=this.$r,o=p.indexOf("("),n=p.substring(1,o),m=p.substring(o),l=m==="()"?0:m.replace(/[^,]/g,"").length+1,k=t.K,j=J.cX(l,k)
for(s=0;s<l;++s)j[s]=s
if(n!==""){r=n.split(",")
s=r.length
for(q=l;s>0;){--q;--s
B.b.i(j,q,r[s])}}return A.lS(j,k)}}
A.cJ.prototype={
c2(){return[this.a,this.b]},
a4(a,b){if(b==null)return!1
return b instanceof A.cJ&&this.$s===b.$s&&J.L(this.a,b.a)&&J.L(this.b,b.b)},
gL(a){return A.iu(this.$s,this.a,this.b,B.t)}}
A.dd.prototype={
c2(){return[this.a,this.b,this.c]},
a4(a,b){var s=this
if(b==null)return!1
return b instanceof A.dd&&s.$s===b.$s&&J.L(s.a,b.a)&&J.L(s.b,b.b)&&J.L(s.c,b.c)},
gL(a){var s=this
return A.iu(s.$s,s.a,s.b,s.c)}}
A.de.prototype={
c2(){return this.a},
a4(a,b){if(b==null)return!1
return b instanceof A.de&&this.$s===b.$s&&A.rl(this.a,b.a)},
gL(a){return A.iu(this.$s,A.nu(this.a),B.t,B.t)}}
A.dU.prototype={
l(a){return"RegExp/"+this.a+"/"+this.b.flags},
geO(){var s=this,r=s.c
if(r!=null)return r
r=s.b
return s.c=A.np(s.a,r.multiline,!r.ignoreCase,r.unicode,r.dotAll,"g")},
cq(a){var s=this.b.exec(a)
if(s==null)return null
return new A.eq(s)},
dv(a,b,c){var s=b.length
if(c>s)throw A.b(A.ad(c,0,s,null,null))
return new A.h_(this,b,c)},
fh(a,b){return this.dv(0,b,0)},
eB(a,b){var s,r=this.geO()
if(r==null)r=A.di(r)
r.lastIndex=b
s=r.exec(a)
if(s==null)return null
return new A.eq(s)},
$iiv:1,
$iqv:1}
A.eq.prototype={
ge2(){return this.b.index},
gci(){var s=this.b
return s.index+s[0].length},
$id0:1,
$ieb:1}
A.h_.prototype={
gE(a){return new A.h0(this.a,this.b,this.c)}}
A.h0.prototype={
gD(){var s=this.d
return s==null?t.cz.a(s):s},
u(){var s,r,q,p,o,n,m=this,l=m.b
if(l==null)return!1
s=m.c
r=l.length
if(s<=r){q=m.a
p=q.eB(l,s)
if(p!=null){m.d=p
o=p.gci()
if(p.b.index===o){s=!1
if(q.b.unicode){q=m.c
n=q+1
if(n<r){if(!(q>=0&&q<r))return A.a(l,q)
q=l.charCodeAt(q)
if(q>=55296&&q<=56319){if(!(n>=0))return A.a(l,n)
s=l.charCodeAt(n)
s=s>=56320&&s<=57343}}}o=(s?o+1:o)+1}m.c=o
return!0}}m.b=m.d=null
return!1},
$iN:1}
A.fR.prototype={
gci(){return this.a+this.c.length},
$id0:1,
ge2(){return this.a}}
A.hn.prototype={
gE(a){return new A.ho(this.a,this.b,this.c)}}
A.ho.prototype={
u(){var s,r,q=this,p=q.c,o=q.b,n=o.length,m=q.a,l=m.length
if(p+n>l){q.d=null
return!1}s=m.indexOf(o,p)
if(s<0){q.c=l+1
q.d=null
return!1}r=s+n
q.d=new A.fR(s,o)
q.c=r===q.c?r+1:r
return!0},
gD(){var s=this.d
s.toString
return s},
$iN:1}
A.h4.prototype={
aQ(){var s=this.b
if(s===this)throw A.b(new A.c_("Local '"+this.a+"' has not been initialized."))
return s},
a9(){var s=this.b
if(s===this)throw A.b(A.il(this.a))
return s},
scp(a){var s=this
if(s.b!==s)throw A.b(new A.c_("Local '"+s.a+"' has already been initialized."))
s.b=a}}
A.c1.prototype={
gfB(a){return a.byteLength},
gX(a){return B.eM},
cc(a,b,c){A.kC(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
fj(a){return this.cc(a,0,null)},
cb(a,b,c){A.kC(a,b,c)
return c==null?new DataView(a,b):new DataView(a,b,c)},
fi(a){return this.cb(a,0,null)},
$iP:1,
$ic1:1}
A.d1.prototype={$id1:1}
A.e1.prototype={
gR(a){if(((a.$flags|0)&2)!==0)return new A.km(a.buffer)
else return a.buffer},
ia(a,b,c,d){var s=A.ad(b,0,c,d,null)
throw A.b(s)},
eh(a,b,c,d){if(b>>>0!==b||b>c)this.ia(a,b,c,d)},
$ia4:1}
A.km.prototype={
gfB(a){return this.a.byteLength},
cc(a,b,c){var s=A.lV(this.a,b,c)
s.$flags=3
return s},
fj(a){return this.cc(0,0,null)},
cb(a,b,c){var s=A.ql(this.a,b,c)
s.$flags=3
return s},
fi(a){return this.cb(0,0,null)}}
A.e0.prototype={
gX(a){return B.eN},
$iP:1,
$ilI:1}
A.ao.prototype={
gj(a){return a.length},
f4(a,b,c,d,e){var s,r,q
t.dn.a(d)
s=a.length
this.eh(a,b,s,"start")
this.eh(a,c,s,"end")
if(b>c)throw A.b(A.ad(b,0,c,null,null))
r=c-b
if(e<0)throw A.b(A.K(e,null))
q=d.length
if(q-e<r)throw A.b(A.O("Not enough elements"))
if(e!==0||q!==r)d=d.subarray(e,e+r)
a.set(d,b)},
$iat:1,
$iaQ:1}
A.c2.prototype={
t(a,b){A.bS(b,a,a.length)
return a[b]},
i(a,b,c){A.oh(c)
a.$flags&2&&A.c(a)
A.bS(b,a,a.length)
a[b]=c},
F(a,b,c,d,e){t.bM.a(d)
a.$flags&2&&A.c(a,5)
if(t.d4.b(d)){this.f4(a,b,c,d,e)
return}this.e4(a,b,c,d,e)},
H(a,b,c,d){return this.F(a,b,c,d,0)},
$io:1,
$il:1,
$in:1}
A.aU.prototype={
i(a,b,c){A.A(c)
a.$flags&2&&A.c(a)
A.bS(b,a,a.length)
a[b]=c},
F(a,b,c,d,e){t.hb.a(d)
a.$flags&2&&A.c(a,5)
if(t.eB.b(d)){this.f4(a,b,c,d,e)
return}this.e4(a,b,c,d,e)},
H(a,b,c,d){return this.F(a,b,c,d,0)},
$io:1,
$il:1,
$in:1}
A.fB.prototype={
gX(a){return B.eO},
$iP:1}
A.fC.prototype={
gX(a){return B.eP},
$iP:1}
A.fD.prototype={
gX(a){return B.eQ},
t(a,b){A.bS(b,a,a.length)
return a[b]},
$iP:1,
$ifo:1}
A.fE.prototype={
gX(a){return B.eR},
t(a,b){A.bS(b,a,a.length)
return a[b]},
$iP:1,
$ilM:1}
A.fF.prototype={
gX(a){return B.eS},
t(a,b){A.bS(b,a,a.length)
return a[b]},
$iP:1}
A.e2.prototype={
gX(a){return B.eV},
t(a,b){A.bS(b,a,a.length)
return a[b]},
$iP:1,
$im_:1}
A.e4.prototype={
gX(a){return B.eW},
t(a,b){A.bS(b,a,a.length)
return a[b]},
$iP:1,
$iiH:1}
A.e5.prototype={
gX(a){return B.eX},
gj(a){return a.length},
t(a,b){A.bS(b,a,a.length)
return a[b]},
$iP:1}
A.aV.prototype={
gX(a){return B.eY},
gj(a){return a.length},
t(a,b){A.bS(b,a,a.length)
return a[b]},
aP(a,b,c){return new Uint8Array(a.subarray(b,A.mm(b,c,a.length)))},
bj(a,b){return this.aP(a,b,null)},
$iP:1,
$iaV:1,
$iap:1}
A.er.prototype={}
A.es.prototype={}
A.et.prototype={}
A.eu.prototype={}
A.bd.prototype={
h(a){return A.eD(v.typeUniverse,this,a)},
P(a){return A.oc(v.typeUniverse,this,a)}}
A.h8.prototype={}
A.kk.prototype={
l(a){return A.aL(this.a,null)}}
A.h7.prototype={
l(a){return this.a}}
A.ez.prototype={$ibN:1}
A.jv.prototype={
$1(a){var s=this.a,r=s.a
s.a=null
r.$0()},
$S:12}
A.ju.prototype={
$1(a){var s,r
this.a.a=t.M.a(a)
s=this.b
r=this.c
s.firstChild?s.removeChild(r):s.appendChild(r)},
$S:45}
A.jw.prototype={
$0(){this.a.$0()},
$S:13}
A.jx.prototype={
$0(){this.a.$0()},
$S:13}
A.ki.prototype={
hi(a,b){if(self.setTimeout!=null)self.setTimeout(A.dm(new A.kj(this,b),0),a)
else throw A.b(A.br("`setTimeout()` not found."))}}
A.kj.prototype={
$0(){this.b.$0()},
$S:0}
A.h1.prototype={
cd(a){var s,r=this,q=r.$ti
q.h("1/?").a(a)
if(a==null)a=q.c.a(a)
if(!r.b)r.a.ec(a)
else{s=r.a
if(q.h("a7<1>").b(a))s.eg(a)
else s.ek(a)}},
dB(a,b){var s
if(b==null)b=A.i9(a)
s=this.a
if(this.b)s.cS(new A.b2(a,b))
else s.cO(new A.b2(a,b))}}
A.ky.prototype={
$1(a){return this.a.$2(0,a)},
$S:5}
A.kz.prototype={
$2(a,b){this.a.$2(1,new A.dN(a,t.l.a(b)))},
$S:64}
A.l5.prototype={
$2(a,b){this.a(A.A(a),b)},
$S:29}
A.cL.prototype={
gD(){var s=this.b
return s==null?this.$ti.c.a(s):s},
iB(a,b){var s,r,q
a=A.A(a)
b=b
s=this.a
for(;;)try{r=s(this,a,b)
return r}catch(q){b=q
a=1}},
u(){var s,r,q,p,o=this,n=null,m=0
for(;;){s=o.d
if(s!=null)try{if(s.u()){o.b=s.gD()
return!0}else o.d=null}catch(r){n=r
m=1
o.d=null}q=o.iB(m,n)
if(1===q)return!0
if(0===q){o.b=null
p=o.e
if(p==null||p.length===0){o.a=A.o6
return!1}if(0>=p.length)return A.a(p,-1)
o.a=p.pop()
m=0
n=null
continue}if(2===q){m=0
n=null
continue}if(3===q){n=o.c
o.c=null
p=o.e
if(p==null||p.length===0){o.b=null
o.a=A.o6
throw n
return!1}if(0>=p.length)return A.a(p,-1)
o.a=p.pop()
m=1
continue}throw A.b(A.O("sync*"))}return!1},
jY(a){var s,r,q=this
if(a instanceof A.cc){s=a.a()
r=q.e
if(r==null)r=q.e=[]
B.b.k(r,q.a)
q.a=s
return 2}else{q.d=J.bx(a)
return 2}},
$iN:1}
A.cc.prototype={
gE(a){return new A.cL(this.a(),this.$ti.h("cL<1>"))}}
A.b2.prototype={
l(a){return A.G(this.a)},
$iR:1,
gbi(){return this.b}}
A.id.prototype={
$0(){this.c.a(null)
this.b.hv(null)},
$S:0}
A.h5.prototype={
dB(a,b){var s=this.a
if((s.a&30)!==0)throw A.b(A.O("Future already completed"))
s.cO(A.te(a,b))},
dA(a){return this.dB(a,null)}}
A.cz.prototype={
cd(a){var s,r=this.$ti
r.h("1/?").a(a)
s=this.a
if((s.a&30)!==0)throw A.b(A.O("Future already completed"))
s.ec(r.h("1/").a(a))},
j1(){return this.cd(null)}}
A.cB.prototype={
jy(a){var s
if((this.c&15)!==6)return!0
s=this.b.b
return s.dj(s,t.al.a(this.d),a.a,t.y,t.K)},
jq(a){var s,r=this,q=r.e,p=null,o=t.z,n=t.K,m=a.a,l=r.b.b
if(t.V.b(q))p=l.iC(l,q,m,a.b,o,n,t.l)
else p=l.dj(l,t.w.a(q),m,o,n)
try{o=r.$ti.h("2/").a(p)
return o}catch(s){if(t.c.b(A.a3(s))){if((r.c&1)!==0)throw A.b(A.K("The error handler of Future.then must return a value of the returned future's type","onError"))
throw A.b(A.K("The error handler of Future.catchError must return a value of the future's type","onError"))}else throw s}}}
A.S.prototype={
fM(a,b,c){var s,r,q,p=this.$ti
p.P(c).h("1/(2)").a(a)
s=$.Z
if(s===B.u){if(b!=null&&!t.V.b(b)&&!t.w.b(b))throw A.b(A.ba(b,"onError",u.c))}else{r=p.c
a=s.f0(s,c.h("@<0/>").P(r).h("1(2)").a(a),c.h("0/"),r)
if(b!=null)b=A.tS(b,s)}q=new A.S(s,c.h("S<0>"))
r=b==null?1:3
this.cM(new A.cB(q,r,a,b,p.h("@<1>").P(c).h("cB<1,2>")))
return q},
fc(a,b,c){var s,r=this.$ti
r.P(c).h("1/(2)").a(a)
s=new A.S($.Z,c.h("S<0>"))
this.cM(new A.cB(s,19,a,b,r.h("@<1>").P(c).h("cB<1,2>")))
return s},
iH(a){this.a=this.a&1|16
this.c=a},
c_(a){this.a=a.a&30|this.a&1
this.c=a.c},
cM(a){var s,r=this,q=r.a
if(q<=3){a.a=t.F.a(r.c)
r.c=a}else{if((q&4)!==0){s=t._.a(r.c)
if((s.a&24)===0){s.cM(a)
return}r.c_(s)}q=r.b
q.bF(q,new A.jX(r,a))}},
eS(a){var s,r,q,p,o,n,m=this,l={}
l.a=a
if(a==null)return
s=m.a
if(s<=3){r=t.F.a(m.c)
m.c=a
if(r!=null){q=a.a
for(p=a;q!=null;p=q,q=o)o=q.a
p.a=r}}else{if((s&4)!==0){n=t._.a(m.c)
if((n.a&24)===0){n.eS(a)
return}m.c_(n)}l.a=m.c5(a)
s=m.b
s.bF(s,new A.k1(l,m))}},
bE(){var s=t.F.a(this.c)
this.c=null
return this.c5(s)},
c5(a){var s,r,q
for(s=a,r=null;s!=null;r=s,s=q){q=s.a
s.a=r}return r},
hv(a){var s,r=this,q=r.$ti
q.h("1/").a(a)
if(q.h("a7<1>").b(a))A.k_(a,r,!0)
else{s=r.bE()
q.c.a(a)
r.a=8
r.c=a
A.cC(r,s)}},
ek(a){var s,r=this
r.$ti.c.a(a)
s=r.bE()
r.a=8
r.c=a
A.cC(r,s)},
hw(a){var s=this.bE()
this.c_(a)
A.cC(this,s)},
cS(a){var s=this.bE()
this.iH(a)
A.cC(this,s)},
ec(a){var s=this.$ti
s.h("1/").a(a)
if(s.h("a7<1>").b(a)){this.eg(a)
return}this.hl(a)},
hl(a){var s,r=this
r.$ti.c.a(a)
r.a^=2
s=r.b
s.bF(s,new A.jZ(r,a))},
eg(a){A.k_(this.$ti.h("a7<1>").a(a),this,!1)
return},
cO(a){var s
this.a^=2
s=this.b
s.bF(s,new A.jY(this,a))},
$ia7:1}
A.jX.prototype={
$0(){A.cC(this.a,this.b)},
$S:0}
A.k1.prototype={
$0(){A.cC(this.b,this.a.a)},
$S:0}
A.k0.prototype={
$0(){A.k_(this.a.a,this.b,!0)},
$S:0}
A.jZ.prototype={
$0(){this.a.ek(this.b)},
$S:0}
A.jY.prototype={
$0(){this.a.cS(this.b)},
$S:0}
A.k4.prototype={
$0(){var s,r,q,p,o,n,m,l,k=this,j=null
try{q=k.a.a
p=q.b.b
j=p.dk(p,t.fO.a(q.d),t.z)}catch(o){s=A.a3(o)
r=A.ch(o)
if(k.c&&t.n.a(k.b.a.c).a===s){q=k.a
q.c=t.n.a(k.b.a.c)}else{q=s
p=r
if(p==null)p=A.i9(q)
n=k.a
n.c=new A.b2(q,p)
q=n}q.b=!0
return}if(j instanceof A.S&&(j.a&24)!==0){if((j.a&16)!==0){q=k.a
q.c=t.n.a(j.c)
q.b=!0}return}if(j instanceof A.S){m=k.b.a
l=new A.S(m.b,m.$ti)
j.fM(new A.k5(l,m),new A.k6(l),t.H)
q=k.a
q.c=l
q.b=!1}},
$S:0}
A.k5.prototype={
$1(a){this.a.hw(this.b)},
$S:12}
A.k6.prototype={
$2(a,b){A.di(a)
t.l.a(b)
this.a.cS(new A.b2(a,b))},
$S:30}
A.k3.prototype={
$0(){var s,r,q,p,o,n,m,l,k
try{q=this.a
p=q.a
o=p.$ti
n=o.c
m=n.a(this.b)
l=p.b.b
q.c=l.dj(l,o.h("2/(1)").a(p.d),m,o.h("2/"),n)}catch(k){s=A.a3(k)
r=A.ch(k)
q=s
p=r
if(p==null)p=A.i9(q)
o=this.a
o.c=new A.b2(q,p)
o.b=!0}},
$S:0}
A.k2.prototype={
$0(){var s,r,q,p,o,n,m,l=this
try{s=t.n.a(l.a.a.c)
p=l.b
if(p.a.jy(s)&&p.a.e!=null){p.c=p.a.jq(s)
p.b=!1}}catch(o){r=A.a3(o)
q=A.ch(o)
p=t.n.a(l.a.a.c)
if(p.a===r){n=l.b
n.c=p
p=n}else{p=r
n=q
if(n==null)n=A.i9(p)
m=l.b
m.c=new A.b2(p,n)
p=m}p.b=!0}},
$S:0}
A.h2.prototype={}
A.hm.prototype={}
A.iN.prototype={
jN(a){var s,r,q,p,o=this
t.M.a(a)
try{q=o.dk(o,a,t.H)
return q}catch(p){s=A.a3(p)
r=A.ch(p)
o.d7(o,s,r)}},
fl(a,b){return new A.iP(this,this.f_(this,b.h("0()").a(a),b),b)},
iX(a){return new A.iO(this,this.f_(this,t.M.a(a),t.H))},
d7(a,b,c){var s,r,q,p,o,n,m,l
t.l.a(c)
s=null
if(s==null){A.u2(b,c)
return}r=s.gdZ()
q=r.gjX()
p=$.Z
try{$.Z=q
s.jp(r,r.gde(),a,b,c)
$.Z=p}catch(m){o=A.a3(m)
n=A.ch(m)
$.Z=p
l=b===o?c:n
q.d7(r,o,l)}},
dk(a,b,c){var s,r,q
c.h("0()").a(b)
r=$.Z
if(r===a)return b.$0()
s=r
$.Z=a
try{r=b.$0()
return r}finally{$.Z=s}q=null.gdZ()
return null.jZ(q,q.gde(),a,b)},
dj(a,b,c,d,e){var s,r,q
d.h("@<0>").P(e).h("1(2)").a(b)
e.a(c)
r=$.Z
if(r===a)return b.$1(c)
s=r
$.Z=a
try{r=b.$1(c)
return r}finally{$.Z=s}q=null.gdZ()
return null.jp(q,q.gde(),a,b,c)},
iC(a,b,c,d,e,f,g){var s,r,q
e.h("@<0>").P(f).P(g).h("1(2,3)").a(b)
f.a(c)
g.a(d)
r=$.Z
if(r===a)return b.$2(c,d)
s=r
$.Z=a
try{r=b.$2(c,d)
return r}finally{$.Z=s}q=null.gdZ()
return null.k_(q,q.gde(),a,b,c,d)},
f_(a,b,c){c.h("0()").a(b)
return b},
f0(a,b,c,d){c.h("@<0>").P(d).h("1(2)").a(b)
return b},
eZ(a,b,c,d,e){c.h("@<0>").P(d).P(e).h("1(2,3)").a(b)
return b},
hR(a,b,c){return null},
bF(a,b){A.u3(a,t.M.a(b))
return},
eo(a,b,c){t.M.a(c)
return A.nG(b,B.u!==a?a.fl(c,t.H):c)}}
A.iP.prototype={
$0(){var s=this.a
return s.dk(s,this.b,this.c)},
$S(){return this.c.h("0()")}}
A.iO.prototype={
$0(){return this.a.jN(this.b)},
$S:0}
A.kU.prototype={
$0(){A.nk(this.a,this.b)},
$S:0}
A.bg.prototype={
gE(a){var s=this,r=new A.cF(s,s.r,A.q(s).h("cF<1>"))
r.c=s.e
return r},
gj(a){return this.a},
gT(a){return this.a===0},
gaT(a){return this.a!==0},
G(a,b){var s,r
if(typeof b=="string"&&b!=="__proto__"){s=this.b
if(s==null)return!1
return t.g.a(s[b])!=null}else if(typeof b=="number"&&(b&1073741823)===b){r=this.c
if(r==null)return!1
return t.g.a(r[b])!=null}else return this.hz(b)},
hz(a){var s=this.d
if(s==null)return!1
return this.d3(s[this.cT(a)],a)>=0},
k(a,b){var s,r,q=this
A.q(q).c.a(b)
if(typeof b=="string"&&b!=="__proto__"){s=q.b
return q.ej(s==null?q.b=A.mg():s,b)}else if(typeof b=="number"&&(b&1073741823)===b){r=q.c
return q.ej(r==null?q.c=A.mg():r,b)}else return q.hj(b)},
hj(a){var s,r,q,p=this
A.q(p).c.a(a)
s=p.d
if(s==null)s=p.d=A.mg()
r=p.cT(a)
q=s[r]
if(q==null)s[r]=[p.cR(a)]
else{if(p.d3(q,a)>=0)return!1
q.push(p.cR(a))}return!0},
ej(a,b){A.q(this).c.a(b)
if(t.g.a(a[b])!=null)return!1
a[b]=this.cR(b)
return!0},
cR(a){var s=this,r=new A.he(A.q(s).c.a(a))
if(s.e==null)s.e=s.f=r
else s.f=s.f.b=r;++s.a
s.r=s.r+1&1073741823
return r},
cT(a){return J.bi(a)&1073741823},
d3(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.L(a[r].a,b))return r
return-1},
$ilQ:1}
A.ep.prototype={
cT(a){return A.mD(a)&1073741823},
d3(a,b){var s,r,q
if(a==null)return-1
s=a.length
for(r=0;r<s;++r){q=a[r].a
if(q==null?b==null:q===b)return r}return-1}}
A.he.prototype={}
A.cF.prototype={
gD(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s=this,r=s.c,q=s.a
if(s.b!==q.r)throw A.b(A.az(q))
else if(r==null){s.d=null
return!1}else{s.d=s.$ti.h("1?").a(r.a)
s.c=r.b
return!0}},
$iN:1}
A.z.prototype={
gE(a){return new A.bG(a,this.gj(a),A.aM(a).h("bG<z.E>"))},
a2(a,b){return this.t(a,b)},
gT(a){return this.gj(a)===0},
gaT(a){return!this.gT(a)},
gaS(a){if(this.gj(a)===0)throw A.b(A.bZ())
return this.t(a,0)},
ck(a,b){var s,r
A.aM(a).h("t(z.E)").a(b)
s=this.gj(a)
for(r=0;r<s;++r){if(!b.$1(this.t(a,r)))return!1
if(s!==this.gj(a))throw A.b(A.az(a))}return!0},
bw(a,b,c,d){var s,r,q
d.a(b)
A.aM(a).P(d).h("1(1,z.E)").a(c)
s=this.gj(a)
for(r=b,q=0;q<s;++q){r=c.$2(r,this.t(a,q))
if(s!==this.gj(a))throw A.b(A.az(a))}return r},
aJ(a,b){return A.cx(a,b,null,A.aM(a).h("z.E"))},
dU(a,b){return A.cx(a,0,A.eN(b,"count",t.S),A.aM(a).h("z.E"))},
O(a,b,c,d){var s,r,q=A.aM(a)
q.h("z.E?").a(d)
s=d==null?q.h("z.E").a(d):d
A.aE(b,c,this.gj(a))
for(r=b;r<c;++r)this.i(a,r,s)},
F(a,b,c,d,e){var s,r,q,p,o
A.aM(a).h("l<z.E>").a(d)
A.aE(b,c,this.gj(a))
s=c-b
if(s===0)return
A.aD(e,"skipCount")
if(t.j.b(d)){r=e
q=d}else{q=J.hH(d,e).bz(0,!1)
r=0}p=J.bh(q)
if(r+s>p.gj(q))throw A.b(A.nm())
if(r<b)for(o=s-1;o>=0;--o)this.i(a,b+o,p.t(q,r+o))
else for(o=0;o<s;++o)this.i(a,b+o,p.t(q,r+o))},
H(a,b,c,d){return this.F(a,b,c,d,0)},
cr(a,b,c){var s
if(c<0)c=0
for(s=c;s<this.gj(a);++s)if(J.L(this.t(a,s),b))return s
return-1},
js(a,b){return this.cr(a,b,0)},
aI(a,b,c){A.aM(a).h("l<z.E>").a(c)
this.H(a,b,b+c.length,c)},
l(a){return A.ih(a,"[","]")},
$io:1,
$il:1,
$in:1}
A.a9.prototype={
bc(a,b){var s,r,q,p=A.q(this)
p.h("~(a9.K,a9.V)").a(b)
for(s=this.gaU(),s=s.gE(s),p=p.h("a9.V");s.u();){r=s.gD()
q=this.t(0,r)
b.$2(r,q==null?p.a(q):q)}},
gcj(){return this.gaU().fC(0,new A.io(this),A.q(this).h("aB<a9.K,a9.V>"))},
gj(a){var s=this.gaU()
return s.gj(s)},
gT(a){var s=this.gaU()
return s.gT(s)},
l(a){return A.lT(this)},
$ibb:1}
A.io.prototype={
$1(a){var s=this.a,r=A.q(s)
r.h("a9.K").a(a)
s=s.t(0,a)
if(s==null)s=r.h("a9.V").a(s)
return new A.aB(a,s,r.h("aB<a9.K,a9.V>"))},
$S(){return A.q(this.a).h("aB<a9.K,a9.V>(a9.K)")}}
A.ip.prototype={
$2(a,b){var s,r=this.a
if(!r.a)this.b.a+=", "
r.a=!1
r=this.b
s=A.G(a)
r.a=(r.a+=s)+": "
s=A.G(b)
r.a+=s},
$S:14}
A.bJ.prototype={
gT(a){return this.gj(this)===0},
gaT(a){return this.gj(this)!==0},
gak(a){var s,r=this
if(r.gj(r)>1)throw A.b(A.lN())
s=r.gE(r)
if(!s.u())throw A.b(A.bZ())
return s.gD()},
l(a){return A.ih(this,"{","}")},
bI(a,b){var s
A.q(this).h("t(1)").a(b)
for(s=this.gE(this);s.u();)if(b.$1(s.gD()))return!0
return!1},
aJ(a,b){return A.nE(this,b,A.q(this).c)},
a2(a,b){var s,r
A.aD(b,"index")
s=this.gE(this)
for(r=b;s.u();){if(r===0)return s.gD();--r}throw A.b(A.ig(b,b-r,this,"index"))},
$io:1,
$il:1,
$icv:1}
A.ew.prototype={}
A.hc.prototype={
t(a,b){var s,r=this.b
if(r==null)return this.c.t(0,b)
else if(typeof b!="string")return null
else{s=r[b]
return typeof s=="undefined"?this.iq(b):s}},
gj(a){return this.b==null?this.c.a:this.c0().length},
gT(a){return this.gj(0)===0},
gaU(){if(this.b==null){var s=this.c
return new A.aR(s,A.q(s).h("aR<1>"))}return new A.hd(this)},
bc(a,b){var s,r,q,p,o=this
t.cA.a(b)
if(o.b==null)return o.c.bc(0,b)
s=o.c0()
for(r=0;r<s.length;++r){q=s[r]
p=o.b[q]
if(typeof p=="undefined"){p=A.kD(o.a[q])
o.b[q]=p}b.$2(q,p)
if(s!==o.c)throw A.b(A.az(o))}},
c0(){var s=t.bE.a(this.c)
if(s==null)s=this.c=A.i(Object.keys(this.a),t.s)
return s},
iq(a){var s
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
s=A.kD(this.a[a])
return this.b[a]=s}}
A.hd.prototype={
gj(a){return this.a.gj(0)},
a2(a,b){var s=this.a
if(s.b==null)s=s.gaU().a2(0,b)
else{s=s.c0()
if(!(b>=0&&b<s.length))return A.a(s,b)
s=s[b]}return s},
gE(a){var s=this.a
if(s.b==null){s=s.gaU()
s=s.gE(s)}else{s=s.c0()
s=new J.cl(s,s.length,A.M(s).h("cl<1>"))}return s}}
A.ko.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:true})
return s}catch(r){}return null},
$S:15}
A.kn.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:false})
return s}catch(r){}return null},
$S:15}
A.f_.prototype={
fq(a,b){t.L.a(a)
if(b===!0)return B.aT.I(a)
else return B.aS.I(a)}}
A.hr.prototype={
I(a){var s,r,q,p,o,n
A.r(a)
s=a.length
r=A.aE(0,null,s)
q=new Uint8Array(r)
for(p=~this.a,o=0;o<r;++o){if(!(o<s))return A.a(a,o)
n=a.charCodeAt(o)
if((n&p)!==0)throw A.b(A.ba(a,"string","Contains invalid characters."))
if(!(o<r))return A.a(q,o)
q[o]=n}return q}}
A.f0.prototype={}
A.hq.prototype={
I(a){var s,r,q,p,o
t.L.a(a)
s=a.length
r=A.aE(0,null,s)
for(q=~this.b,p=0;p<r;++p){if(!(p<s))return A.a(a,p)
o=a[p]
if((o&q)!==0){if(!this.a)throw A.b(A.C("Invalid value in input: "+o,null,null))
return this.hA(a,0,r)}}return A.bL(a,0,r)},
hA(a,b,c){var s,r,q,p,o
t.L.a(a)
for(s=~this.b,r=a.length,q=b,p="";q<c;++q){if(!(q<r))return A.a(a,q)
o=a[q]
p+=A.Y((o&s)!==0?65533:o)}return p.charCodeAt(0)==0?p:p}}
A.dD.prototype={}
A.cU.prototype={
gdF(){return this.a},
jA(a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=u.n,a="Invalid base64 encoding length ",a0=a3.length,a1=A.aE(0,null,a0),a2=$.mP()
for(s=a2.length,r=null,q=0,p=-1,o=-1,n=0,m=0;m<a1;m=l){l=m+1
if(!(m<a0))return A.a(a3,m)
k=a3.charCodeAt(m)
if(k===37){j=l+2
if(j<=a1){if(!(l<a0))return A.a(a3,l)
i=A.oQ(a3.charCodeAt(l))
h=l+1
if(!(h<a0))return A.a(a3,h)
g=A.oQ(a3.charCodeAt(h))
f=i*16+g-(g&256)
if(f===37)f=-1
l=j}else f=-1}else f=k
if(0<=f&&f<=127){if(!(f>=0&&f<s))return A.a(a2,f)
e=a2[f]
if(e>=0){if(!(e<64))return A.a(b,e)
f=b.charCodeAt(e)
if(f===k)continue
k=f}else{if(e===-1){if(p<0){h=r==null?null:r.a.length
if(h==null)h=0
p=h+(m-q)
o=m}++n
if(k===61)continue}k=f}if(e!==-2){if(r==null){r=new A.bp("")
h=r}else h=r
h.a+=B.e.a7(a3,q,m)
d=A.Y(k)
h.a+=d
q=l
continue}}throw A.b(A.C("Invalid base64 data",a3,m))}if(r!=null){a0=B.e.a7(a3,q,a1)
a0=r.a+=a0
s=a0.length
if(p>=0)A.nb(a3,o,a1,p,n,s)
else{c=B.a.A(s-1,4)+1
if(c===1)throw A.b(A.C(a,a3,a1))
while(c<4){a0+="="
r.a=a0;++c}}a0=r.a
return B.e.cC(a3,0,a1,a0.charCodeAt(0)==0?a0:a0)}if(p>=0)A.nb(a3,o,a1,p,n,a1)
else{c=B.a.A(a1,4)
if(c===1)throw A.b(A.C(a,a3,a1))
if(c>1)a3=B.e.cC(a3,a1,a1,c===2?"==":"=")}return a3}}
A.dE.prototype={
I(a){var s
t.L.a(a)
s=a.length
if(s===0)return""
s=new A.jz(this.a?"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_":u.n).jd(a,0,s,!0)
s.toString
return A.bL(s,0,null)}}
A.jz.prototype={
jd(a,b,c,d){var s,r,q,p,o
t.L.a(a)
s=this.a
r=(s&3)+(c-b)
q=B.a.q(r,3)
p=q*4
if(r-q*3>0)p+=4
o=new Uint8Array(p)
this.a=A.r_(this.b,a,b,c,!0,o,0,s)
if(p>0)return o
return null}}
A.f4.prototype={
I(a){var s,r,q,p
A.r(a)
s=A.aE(0,null,a.length)
if(0===s)return new Uint8Array(0)
r=new A.jy()
q=r.j3(a,0,s)
q.toString
p=r.a
if(p<-1)A.d(A.C("Missing padding character",a,s))
if(p>0)A.d(A.C("Invalid length, must be multiple of four",a,s))
r.a=-1
return q}}
A.jy.prototype={
j3(a,b,c){var s,r=this,q=r.a
if(q<0){r.a=A.nS(a,b,c,q)
return null}if(b===c)return new Uint8Array(0)
s=A.qX(a,b,c,q)
r.a=A.qZ(a,b,c,s,0,r.a)
return s}}
A.f9.prototype={$ibe:1}
A.da.prototype={}
A.ay.prototype={}
A.Q.prototype={
b9(a){A.q(this).h("be<Q.T>").a(a)
throw A.b(A.br("This converter does not support chunked conversions: "+this.l(0)))}}
A.fe.prototype={}
A.dW.prototype={
l(a){var s=A.fg(this.a)
return(this.b!=null?"Converting object to an encodable object failed:":"Converting object did not return an encodable object:")+" "+s}}
A.fv.prototype={
l(a){return"Cyclic error in JSON stringify"}}
A.fu.prototype={
dC(a,b){var s=A.tH(a,this.gj9().a)
return s},
bt(a,b){var s=A.rb(a,this.gdF().b,null)
return s},
gdF(){return B.da},
gj9(){return B.d9}}
A.fx.prototype={}
A.fw.prototype={}
A.kd.prototype={
fR(a){var s,r,q,p,o,n,m=a.length
for(s=this.c,r=0,q=0;q<m;++q){p=a.charCodeAt(q)
if(p>92){if(p>=55296){o=p&64512
if(o===55296){n=q+1
n=!(n<m&&(a.charCodeAt(n)&64512)===56320)}else n=!1
if(!n)if(o===56320){o=q-1
o=!(o>=0&&(a.charCodeAt(o)&64512)===55296)}else o=!1
else o=!0
if(o){if(q>r)s.a+=B.e.a7(a,r,q)
r=q+1
o=A.Y(92)
s.a+=o
o=A.Y(117)
s.a+=o
o=A.Y(100)
s.a+=o
o=p>>>8&15
o=A.Y(o<10?48+o:87+o)
s.a+=o
o=p>>>4&15
o=A.Y(o<10?48+o:87+o)
s.a+=o
o=p&15
o=A.Y(o<10?48+o:87+o)
s.a+=o}}continue}if(p<32){if(q>r)s.a+=B.e.a7(a,r,q)
r=q+1
o=A.Y(92)
s.a+=o
switch(p){case 8:o=A.Y(98)
s.a+=o
break
case 9:o=A.Y(116)
s.a+=o
break
case 10:o=A.Y(110)
s.a+=o
break
case 12:o=A.Y(102)
s.a+=o
break
case 13:o=A.Y(114)
s.a+=o
break
default:o=A.Y(117)
s.a+=o
o=A.Y(48)
s.a=(s.a+=o)+o
o=p>>>4&15
o=A.Y(o<10?48+o:87+o)
s.a+=o
o=p&15
o=A.Y(o<10?48+o:87+o)
s.a+=o
break}}else if(p===34||p===92){if(q>r)s.a+=B.e.a7(a,r,q)
r=q+1
o=A.Y(92)
s.a+=o
o=A.Y(p)
s.a+=o}}if(r===0)s.a+=a
else if(r<m)s.a+=B.e.a7(a,r,m)},
cQ(a){var s,r,q,p
for(s=this.a,r=s.length,q=0;q<r;++q){p=s[q]
if(a==null?p==null:a===p)throw A.b(new A.fv(a,null))}B.b.k(s,a)},
cF(a){var s,r,q,p,o=this
if(o.fQ(a))return
o.cQ(a)
try{s=o.b.$1(a)
if(!o.fQ(s)){q=A.nq(a,null,o.geR())
throw A.b(q)}q=o.a
if(0>=q.length)return A.a(q,-1)
q.pop()}catch(p){r=A.a3(p)
q=A.nq(a,r,o.geR())
throw A.b(q)}},
fQ(a){var s,r,q=this
if(typeof a=="number"){if(!isFinite(a))return!1
q.c.a+=B.w.l(a)
return!0}else if(a===!0){q.c.a+="true"
return!0}else if(a===!1){q.c.a+="false"
return!0}else if(a==null){q.c.a+="null"
return!0}else if(typeof a=="string"){s=q.c
s.a+='"'
q.fR(a)
s.a+='"'
return!0}else if(t.j.b(a)){q.cQ(a)
q.jU(a)
s=q.a
if(0>=s.length)return A.a(s,-1)
s.pop()
return!0}else if(t.eO.b(a)){q.cQ(a)
r=q.jV(a)
s=q.a
if(0>=s.length)return A.a(s,-1)
s.pop()
return r}else return!1},
jU(a){var s,r,q=this.c
q.a+="["
s=J.bh(a)
if(s.gaT(a)){this.cF(s.t(a,0))
for(r=1;r<s.gj(a);++r){q.a+=","
this.cF(s.t(a,r))}}q.a+="]"},
jV(a){var s,r,q,p,o,n,m=this,l={}
if(a.gT(a)){m.c.a+="{}"
return!0}s=a.gj(a)*2
r=A.d_(s,null,!1,t.X)
q=l.a=0
l.b=!0
a.bc(0,new A.ke(l,r))
if(!l.b)return!1
p=m.c
p.a+="{"
for(o='"';q<s;q+=2,o=',"'){p.a+=o
m.fR(A.r(r[q]))
p.a+='":'
n=q+1
if(!(n<s))return A.a(r,n)
m.cF(r[n])}p.a+="}"
return!0}}
A.ke.prototype={
$2(a,b){var s,r
if(typeof a!="string")this.a.b=!1
s=this.b
r=this.a
B.b.i(s,r.a++,a)
B.b.i(s,r.a++,b)},
$S:14}
A.kc.prototype={
geR(){var s=this.c.a
return s.charCodeAt(0)==0?s:s}}
A.fy.prototype={
bK(a){var s
t.L.a(a)
s=B.db.I(a)
return s}}
A.fz.prototype={}
A.fV.prototype={
bK(a){t.L.a(a)
return B.eZ.I(a)}}
A.fX.prototype={
I(a){var s,r,q,p,o
A.r(a)
s=a.length
r=A.aE(0,null,s)
if(r===0)return new Uint8Array(0)
q=new Uint8Array(r*3)
p=new A.kp(q)
if(p.hV(a,0,r)!==r){o=r-1
if(!(o>=0&&o<s))return A.a(a,o)
p.dr()}return B.d.aP(q,0,p.b)}}
A.kp.prototype={
dr(){var s,r=this,q=r.c,p=r.b,o=r.b=p+1
q.$flags&2&&A.c(q)
s=q.length
if(!(p<s))return A.a(q,p)
q[p]=239
p=r.b=o+1
if(!(o<s))return A.a(q,o)
q[o]=191
r.b=p+1
if(!(p<s))return A.a(q,p)
q[p]=189},
iT(a,b){var s,r,q,p,o,n=this
if((b&64512)===56320){s=65536+((a&1023)<<10)|b&1023
r=n.c
q=n.b
p=n.b=q+1
r.$flags&2&&A.c(r)
o=r.length
if(!(q<o))return A.a(r,q)
r[q]=s>>>18|240
q=n.b=p+1
if(!(p<o))return A.a(r,p)
r[p]=s>>>12&63|128
p=n.b=q+1
if(!(q<o))return A.a(r,q)
r[q]=s>>>6&63|128
n.b=p+1
if(!(p<o))return A.a(r,p)
r[p]=s&63|128
return!0}else{n.dr()
return!1}},
hV(a,b,c){var s,r,q,p,o,n,m,l,k=this
if(b!==c){s=c-1
if(!(s>=0&&s<a.length))return A.a(a,s)
s=(a.charCodeAt(s)&64512)===55296}else s=!1
if(s)--c
for(s=k.c,r=s.$flags|0,q=s.length,p=a.length,o=b;o<c;++o){if(!(o<p))return A.a(a,o)
n=a.charCodeAt(o)
if(n<=127){m=k.b
if(m>=q)break
k.b=m+1
r&2&&A.c(s)
s[m]=n}else{m=n&64512
if(m===55296){if(k.b+4>q)break
m=o+1
if(!(m<p))return A.a(a,m)
if(k.iT(n,a.charCodeAt(m)))o=m}else if(m===56320){if(k.b+3>q)break
k.dr()}else if(n<=2047){m=k.b
l=m+1
if(l>=q)break
k.b=l
r&2&&A.c(s)
if(!(m<q))return A.a(s,m)
s[m]=n>>>6|192
k.b=l+1
s[l]=n&63|128}else{m=k.b
if(m+2>=q)break
l=k.b=m+1
r&2&&A.c(s)
if(!(m<q))return A.a(s,m)
s[m]=n>>>12|224
m=k.b=l+1
if(!(l<q))return A.a(s,l)
s[l]=n>>>6&63|128
k.b=m+1
if(!(m<q))return A.a(s,m)
s[m]=n&63|128}}}return o}}
A.fW.prototype={
I(a){return new A.hs(this.a).em(t.L.a(a),0,null,!0)}}
A.hs.prototype={
em(a,b,c,d){var s,r,q,p,o,n,m,l=this
t.L.a(a)
s=A.aE(b,c,a.length)
if(b===s)return""
if(a instanceof Uint8Array){r=a
q=r
p=0}else{q=A.ry(a,b,s)
s-=b
p=b
b=0}if(s-b>=15){o=l.a
n=A.rx(o,q,b,s)
if(n!=null){if(!o)return n
if(n.indexOf("\ufffd")<0)return n}}n=l.cU(q,b,s,!0)
o=l.b
if((o&1)!==0){m=A.rz(o)
l.b=0
throw A.b(A.C(m,a,p+l.c))}return n},
cU(a,b,c,d){var s,r,q=this
if(c-b>1000){s=B.a.q(b+c,2)
r=q.cU(a,b,s,!1)
if((q.b&1)!==0)return r
return r+q.cU(a,s,c,d)}return q.j6(a,b,c,d)},
j6(a,b,a0,a1){var s,r,q,p,o,n,m,l,k=this,j="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFFFFFFFFFFFFFFFFGGGGGGGGGGGGGGGGHHHHHHHHHHHHHHHHHHHHHHHHHHHIHHHJEEBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKCCCCCCCCCCCCDCLONNNMEEEEEEEEEEE",i=" \x000:XECCCCCN:lDb \x000:XECCCCCNvlDb \x000:XECCCCCN:lDb AAAAA\x00\x00\x00\x00\x00AAAAA00000AAAAA:::::AAAAAGG000AAAAA00KKKAAAAAG::::AAAAA:IIIIAAAAA000\x800AAAAA\x00\x00\x00\x00 AAAAA",h=65533,g=k.b,f=k.c,e=new A.bp(""),d=b+1,c=a.length
if(!(b>=0&&b<c))return A.a(a,b)
s=a[b]
A:for(r=k.a;;){for(;;d=o){if(!(s>=0&&s<256))return A.a(j,s)
q=j.charCodeAt(s)&31
f=g<=32?s&61694>>>q:(s&63|f<<6)>>>0
p=g+q
if(!(p>=0&&p<144))return A.a(i,p)
g=i.charCodeAt(p)
if(g===0){p=A.Y(f)
e.a+=p
if(d===a0)break A
break}else if((g&1)!==0){if(r)switch(g){case 69:case 67:p=A.Y(h)
e.a+=p
break
case 65:p=A.Y(h)
e.a+=p;--d
break
default:p=A.Y(h)
e.a=(e.a+=p)+p
break}else{k.b=g
k.c=d-1
return""}g=0}if(d===a0)break A
o=d+1
if(!(d>=0&&d<c))return A.a(a,d)
s=a[d]}o=d+1
if(!(d>=0&&d<c))return A.a(a,d)
s=a[d]
if(s<128){for(;;){if(!(o<a0)){n=a0
break}m=o+1
if(!(o>=0&&o<c))return A.a(a,o)
s=a[o]
if(s>=128){n=m-1
o=m
break}o=m}if(n-d<20)for(l=d;l<n;++l){if(!(l<c))return A.a(a,l)
p=A.Y(a[l])
e.a+=p}else{p=A.bL(a,d,n)
e.a+=p}if(n===a0)break A
d=o}else d=o}if(a1&&g>32)if(r){c=A.Y(h)
e.a+=c}else{k.b=77
k.c=a0
return""}k.b=g
k.c=f
c=e.a
return c.charCodeAt(0)==0?c:c}}
A.U.prototype={
ai(a){var s,r,q=this,p=q.c
if(p===0)return q
s=!q.a
r=q.b
p=A.aa(p,r)
return new A.U(p===0?!1:s,r,p)},
hM(a){var s,r,q,p,o,n,m,l=this.c
if(l===0)return $.af()
s=l+a
r=this.b
q=new Uint16Array(s)
for(p=l-1,o=r.length;p>=0;--p){n=p+a
if(!(p<o))return A.a(r,p)
m=r[p]
if(!(n>=0&&n<s))return A.a(q,n)
q[n]=m}o=this.a
n=A.aa(s,q)
return new A.U(n===0?!1:o,q,n)},
hN(a){var s,r,q,p,o,n,m,l,k=this,j=k.c
if(j===0)return $.af()
s=j-a
if(s<=0)return k.a?$.mR():$.af()
r=k.b
q=new Uint16Array(s)
for(p=r.length,o=a;o<j;++o){n=o-a
if(!(o>=0&&o<p))return A.a(r,o)
m=r[o]
if(!(n<s))return A.a(q,n)
q[n]=m}n=k.a
m=A.aa(s,q)
l=new A.U(m===0?!1:n,q,m)
if(n)for(o=0;o<a;++o){if(!(o<p))return A.a(r,o)
if(r[o]!==0)return l.al(0,$.al())}return l},
m(a,b){var s,r,q,p,o,n=this
if(b<0)throw A.b(A.K("shift-amount must be posititve "+b,null))
s=n.c
if(s===0)return n
r=B.a.q(b,16)
if(B.a.A(b,16)===0)return n.hM(r)
q=s+r+1
p=new Uint16Array(q)
A.nY(n.b,s,b,p)
s=n.a
o=A.aa(q,p)
return new A.U(o===0?!1:s,p,o)},
ar(a,b){var s,r,q,p,o,n,m,l,k,j=this
if(b<0)throw A.b(A.K("shift-amount must be posititve "+b,null))
s=j.c
if(s===0)return j
r=B.a.q(b,16)
q=B.a.A(b,16)
if(q===0)return j.hN(r)
p=s-r
if(p<=0)return j.a?$.mR():$.af()
o=j.b
n=new Uint16Array(p)
A.ca(o,s,b,n)
s=j.a
m=A.aa(p,n)
l=new A.U(m===0?!1:s,n,m)
if(s){s=o.length
if(!(r>=0&&r<s))return A.a(o,r)
if((o[r]&B.a.m(1,q)-1)!==0)return l.al(0,$.al())
for(k=0;k<r;++k){if(!(k<s))return A.a(o,k)
if(o[k]!==0)return l.al(0,$.al())}}return l},
J(a,b){var s,r
t.d.a(b)
s=this.a
if(s===b.a){r=A.aq(this.b,this.c,b.b,b.c)
return s?0-r:r}return s?-1:1},
bk(a,b){var s,r,q,p=this,o=p.c,n=a.c
if(o<n)return a.bk(p,b)
if(o===0)return $.af()
if(n===0)return p.a===b?p:p.ai(0)
s=o+1
r=new Uint16Array(s)
A.bs(p.b,o,a.b,n,r)
q=A.aa(s,r)
return new A.U(q===0?!1:b,r,q)},
aK(a,b){var s,r,q,p=this,o=p.c
if(o===0)return $.af()
s=a.c
if(s===0)return p.a===b?p:p.ai(0)
r=new Uint16Array(o)
A.V(p.b,o,a.b,s,r)
q=A.aa(o,r)
return new A.U(q===0?!1:b,r,q)},
e6(a,b){var s,r,q,p,o,n,m,l,k=this.c,j=a.c
k=k<j?k:j
s=this.b
r=a.b
q=new Uint16Array(k)
for(p=s.length,o=r.length,n=0;n<k;++n){if(!(n<p))return A.a(s,n)
m=s[n]
if(!(n<o))return A.a(r,n)
l=r[n]
if(!(n<k))return A.a(q,n)
q[n]=m&l}p=A.aa(k,q)
return new A.U(p===0?!1:b,q,p)},
e5(a,b){var s,r,q,p,o,n=this.c,m=this.b,l=a.b,k=new Uint16Array(n),j=a.c
if(n<j)j=n
for(s=m.length,r=l.length,q=0;q<j;++q){if(!(q<s))return A.a(m,q)
p=m[q]
if(!(q<r))return A.a(l,q)
o=l[q]
if(!(q<n))return A.a(k,q)
k[q]=p&~o}for(q=j;q<n;++q){if(!(q>=0&&q<s))return A.a(m,q)
r=m[q]
if(!(q<n))return A.a(k,q)
k[q]=r}s=A.aa(n,k)
return new A.U(s===0?!1:b,k,s)},
e7(a,b){var s,r,q,p,o,n,m,l,k=this.c,j=a.c,i=k>j?k:j,h=this.b,g=a.b,f=new Uint16Array(i)
if(k<j){s=k
r=a}else{s=j
r=this}for(q=h.length,p=g.length,o=0;o<s;++o){if(!(o<q))return A.a(h,o)
n=h[o]
if(!(o<p))return A.a(g,o)
m=g[o]
if(!(o<i))return A.a(f,o)
f[o]=n|m}l=r.b
for(q=l.length,o=s;o<i;++o){if(!(o>=0&&o<q))return A.a(l,o)
p=l[o]
if(!(o<i))return A.a(f,o)
f[o]=p}q=A.aa(i,f)
return new A.U(q===0?!1:b,f,q)},
bU(a,b){var s,r,q,p=this
t.d.a(b)
if(p.c===0||b.c===0)return $.af()
s=p.a
if(s===b.a){if(s){s=$.al()
return p.aK(s,!0).e7(b.aK(s,!0),!0).bk(s,!0)}return p.e6(b,!1)}if(s){r=p
q=b}else{r=b
q=p}return q.e5(r.aK($.al(),!1),!1)},
bV(a,b){var s,r,q,p=this
if(p.c===0)return b
if(b.c===0)return p
s=p.a
if(s===b.a){if(s){s=$.al()
return p.aK(s,!0).e6(b.aK(s,!0),!0).bk(s,!0)}return p.e7(b,!1)}if(s){r=p
q=b}else{r=b
q=p}s=$.al()
return r.aK(s,!0).e5(q,!0).bk(s,!0)},
v(a,b){var s,r,q=this,p=q.c
if(p===0)return b
s=b.c
if(s===0)return q
r=q.a
if(r===b.a)return q.bk(b,r)
if(A.aq(q.b,p,b.b,s)>=0)return q.aK(b,r)
return b.aK(q,!r)},
al(a,b){var s,r,q=this,p=q.c
if(p===0)return b.ai(0)
s=b.c
if(s===0)return q
r=q.a
if(r!==b.a)return q.bk(b,r)
if(A.aq(q.b,p,b.b,s)>=0)return q.aK(b,r)
return b.aK(q,!r)},
U(a,b){var s,r,q,p,o,n,m,l=this.c,k=b.c
if(l===0||k===0)return $.af()
s=l+k
r=this.b
q=b.b
p=new Uint16Array(s)
for(o=q.length,n=0;n<k;){if(!(n<o))return A.a(q,n)
A.mc(q[n],r,0,p,n,l);++n}o=this.a!==b.a
m=A.aa(s,p)
return new A.U(m===0?!1:o,p,m)},
cX(a){var s,r,q,p
if(this.c<a.c)return $.af()
this.ev(a)
s=$.m7.a9()-$.ek.a9()
r=A.d9($.m6.a9(),$.ek.a9(),$.m7.a9(),s)
q=A.aa(s,r)
p=new A.U(!1,r,q)
return this.a!==a.a&&q>0?p.ai(0):p},
bm(a){var s,r,q,p=this
if(p.c<a.c)return p
p.ev(a)
s=A.d9($.m6.a9(),0,$.ek.a9(),$.ek.a9())
r=A.aa($.ek.a9(),s)
q=new A.U(!1,s,r)
if($.m8.a9()>0)q=q.ar(0,$.m8.a9())
return p.a&&q.c>0?q.ai(0):q},
ev(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this,b=c.c
if(b===$.nV&&a.c===$.nX&&c.b===$.nU&&a.b===$.nW)return
s=a.b
r=a.c
q=r-1
if(!(q>=0&&q<s.length))return A.a(s,q)
p=16-B.a.gC(s[q])
if(p>0){o=new Uint16Array(r+5)
n=A.mb(s,r,p,o)
m=new Uint16Array(b+5)
l=A.mb(c.b,b,p,m)}else{m=A.d9(c.b,0,b,b+2)
n=r
o=s
l=b}q=n-1
if(!(q>=0&&q<o.length))return A.a(o,q)
k=o[q]
j=l-n
i=new Uint16Array(l)
h=A.ma(o,n,j,i)
g=l+1
q=m.$flags|0
if(A.aq(m,l,i,h)>=0){q&2&&A.c(m)
if(!(l>=0&&l<m.length))return A.a(m,l)
m[l]=1
A.V(m,g,i,h,m)}else{q&2&&A.c(m)
if(!(l>=0&&l<m.length))return A.a(m,l)
m[l]=0}q=n+2
f=new Uint16Array(q)
if(!(n>=0&&n<q))return A.a(f,n)
f[n]=1
A.V(f,n+1,o,n,f)
e=l-1
for(q=m.length;j>0;){d=A.r1(k,m,e);--j
A.mc(d,f,0,m,j,n)
if(!(e>=0&&e<q))return A.a(m,e)
if(m[e]<d){h=A.ma(f,n,j,i)
A.V(m,g,i,h,m)
while(--d,m[e]<d)A.V(m,g,i,h,m)}--e}$.nU=c.b
$.nV=b
$.nW=s
$.nX=r
$.m6.b=m
$.m7.b=g
$.ek.b=n
$.m8.b=p},
gL(a){var s,r,q,p,o=new A.jB(),n=this.c
if(n===0)return 6707
s=this.a?83585:429689
for(r=this.b,q=r.length,p=0;p<n;++p){if(!(p<q))return A.a(r,p)
s=o.$2(s,r[p])}return new A.jC().$1(s)},
a4(a,b){if(b==null)return!1
return b instanceof A.U&&this.J(0,b)===0},
gC(a){var s,r,q,p,o,n,m=this.c
if(m===0)return 0
s=this.b
r=m-1
q=s.length
if(!(r>=0&&r<q))return A.a(s,r)
p=s[r]
o=16*r+B.a.gC(p)
if(!this.a)return o
if((p&p-1)!==0)return o
for(n=m-2;n>=0;--n){if(!(n<q))return A.a(s,n)
if(s[n]!==0)return o}return o-1},
V(a,b){if(b.c===0)throw A.b(B.H)
return this.cX(b)},
cB(a,b){if(b.c===0)throw A.b(B.H)
return this.bm(b)},
aG(a,b){return this.J(0,t.d.a(b))>=0},
A(a,b){var s
if(b.c===0)throw A.b(B.H)
s=this.bm(b)
if(s.a)s=b.a?s.al(0,b):s.v(0,b)
return s},
gfw(a){var s
if(this.c!==0){s=this.b
if(0>=s.length)return A.a(s,0)
s=(s[0]&1)===0}else s=!0
return s},
dO(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e
if(b.a)throw A.b(A.K("exponent must be positive: "+b.l(0),null))
if(c.J(0,$.af())<=0)throw A.b(A.K("modulus must be strictly positive: "+c.l(0),null))
if(b.c===0)return $.al()
s=c.c
r=2*s+4
q=b.gC(0)
if(q<=0)return $.al()
p=c.b
o=s-1
if(!(o>=0&&o<p.length))return A.a(p,o)
n=new A.jA(c,c.m(0,16-B.a.gC(p[o])))
m=new Uint16Array(r)
l=new Uint16Array(r)
k=new Uint16Array(s)
j=n.fp(this,k)
for(i=j-1;i>=0;--i){if(!(i<s))return A.a(k,i)
p=k[i]
if(!(i<r))return A.a(m,i)
m[i]=p}for(h=q-2,g=j;h>=0;--h){f=n.h3(m,g,l)
if(b.bU(0,$.al().m(0,h)).c!==0)g=n.eX(m,A.r2(l,f,k,j,m))
else{g=f
e=l
l=m
m=e}}p=A.aa(g,m)
return new A.U(!1,m,p)},
dN(a,b){var s,r=this,q=$.af()
if(b.J(0,q)<=0)throw A.b(A.K("Modulus must be strictly positive: "+b.l(0),null))
s=b.J(0,$.al())
if(s===0)return q
return A.nT(b,r.a||A.aq(r.b,r.c,b.b,b.c)>=0?r.A(0,b):r,!0)},
fU(a,b){var s=this
if(s.c===0)return b.a?b.ai(0):b
if(b.c===0)return s.a?s.ai(0):s
return A.nT(s,b,!1)},
cD(a){var s,r,q,p
for(s=this.c-1,r=this.b,q=r.length,p=0;s>=0;--s){if(!(s<q))return A.a(r,s)
p=p*65536+r[s]}return this.a?-p:p},
l(a){var s,r,q,p,o,n=this,m=n.c
if(m===0)return"0"
if(m===1){if(n.a){m=n.b
if(0>=m.length)return A.a(m,0)
return B.a.l(-m[0])}m=n.b
if(0>=m.length)return A.a(m,0)
return B.a.l(m[0])}s=A.i([],t.s)
m=n.a
r=m?n.ai(0):n
while(r.c>1){q=$.mQ()
if(q.c===0)A.d(B.H)
p=r.bm(q).l(0)
B.b.k(s,p)
o=p.length
if(o===1)B.b.k(s,"000")
if(o===2)B.b.k(s,"00")
if(o===3)B.b.k(s,"0")
r=r.cX(q)}q=r.b
if(0>=q.length)return A.a(q,0)
B.b.k(s,B.a.l(q[0]))
if(m)B.b.k(s,"-")
return new A.c5(s,t.bJ).bx(0)},
dq(a){if(a<10)return 48+a
return 97+a-10},
ah(a,b){var s,r,q,p,o,n,m,l=this
if(b<2||b>36)throw A.b(A.ad(b,2,36,null,null))
s=l.c
if(s===0)return"0"
if(s===1){s=l.b
if(0>=s.length)return A.a(s,0)
r=B.a.ah(s[0],b)
if(l.a)return"-"+r
return r}if(b===16)return l.iO()
q=A.c9(b)
p=A.i([],t.t)
s=l.a
o=s?l.ai(0):l
for(n=q.c===0;o.c!==0;){if(n)A.d(B.H)
m=o.bm(q).cD(0)
o=o.cX(q)
B.b.k(p,l.dq(m))}r=A.bL(new A.c5(p,t.c5),0,null)
if(s)return"-"+r
return r},
iO(){var s,r,q,p,o,n,m,l=this,k=A.i([],t.t)
for(s=l.c-1,r=l.b,q=r.length,p=0;p<s;++p){if(!(p<q))return A.a(r,p)
o=r[p]
for(n=0;n<4;++n){B.b.k(k,l.dq(o&15))
o=o>>>4}}if(!(s>=0&&s<q))return A.a(r,s)
m=r[s]
while(m!==0){B.b.k(k,l.dq(m&15))
m=m>>>4}if(l.a)B.b.k(k,45)
return A.bL(new A.c5(k,t.c5),0,null)},
$idF:1,
$iaI:1}
A.jB.prototype={
$2(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
$S:51}
A.jC.prototype={
$1(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
$S:6}
A.jA.prototype={
fp(a,b){var s,r,q,p,o,n,m=a.a
if(!m){s=this.a
s=A.aq(a.b,a.c,s.b,s.c)>=0}else s=!0
if(s){s=this.a
r=a.bm(s)
if(m&&r.c>0)r=r.v(0,s)
q=r.c
p=r.b}else{q=a.c
p=a.b}for(m=p.length,s=b.$flags|0,o=q;--o,o>=0;){if(!(o<m))return A.a(p,o)
n=p[o]
s&2&&A.c(b)
if(!(o<b.length))return A.a(b,o)
b[o]=n}return q},
eX(a,b){var s
if(b<this.a.c)return b
s=A.aa(b,a)
return this.fp(new A.U(!1,a,s).bm(this.b),a)},
h3(a,b,c){var s,r,q,p,o,n=A.aa(b,a),m=new A.U(!1,a,n),l=m.U(0,m)
for(s=l.c,n=l.b,r=n.length,q=c.$flags|0,p=0;p<s;++p){if(!(p<r))return A.a(n,p)
o=n[p]
q&2&&A.c(c)
if(!(p<c.length))return A.a(c,p)
c[p]=o}for(n=2*b;s<n;++s){q&2&&A.c(c)
if(!(s>=0&&s<c.length))return A.a(c,s)
c[s]=0}return this.eX(c,n)}}
A.bA.prototype={
aG(a,b){return B.a.aG(this.a,t.D.a(b).gk0())},
a4(a,b){if(b==null)return!1
return b instanceof A.bA&&this.a===b.a},
gL(a){return B.a.gL(this.a)},
J(a,b){return B.a.J(this.a,t.D.a(b).a)},
l(a){var s,r,q,p,o=this.a,n=B.a.q(o,36e8)
o%=36e8
s=B.a.q(o,6e7)
o%=6e7
r=s<10?"0":""
q=B.a.q(o,1e6)
p=q<10?"0":""
return""+n+":"+r+s+":"+p+q+"."+B.e.dQ(B.a.l(o%1e6),6,"0")},
$iaI:1}
A.jT.prototype={
l(a){return this.eA()}}
A.R.prototype={
gbi(){return A.qp(this)}}
A.f1.prototype={
l(a){var s=this.a
if(s!=null)return"Assertion failed: "+A.fg(s)
return"Assertion failed"}}
A.bN.prototype={}
A.aO.prototype={
gd_(){return"Invalid argument"+(!this.a?"(s)":"")},
gcZ(){return""},
l(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+A.G(p),n=s.gd_()+q+o
if(!s.a)return n
return n+s.gcZ()+": "+A.fg(s.gdJ())},
gdJ(){return this.b}}
A.bI.prototype={
gdJ(){return A.oj(this.b)},
gd_(){return"RangeError"},
gcZ(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+A.G(q):""
else if(q==null)s=": Not greater than or equal to "+A.G(r)
else if(q>r)s=": Not in inclusive range "+A.G(r)+".."+A.G(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+A.G(r)
return s}}
A.fk.prototype={
gdJ(){return A.A(this.b)},
gd_(){return"RangeError"},
gcZ(){if(A.A(this.b)<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
$ibI:1,
gj(a){return this.f}}
A.bq.prototype={
l(a){return"Unsupported operation: "+this.a}}
A.fT.prototype={
l(a){return"UnimplementedError: "+this.a},
$ibq:1}
A.bo.prototype={
l(a){return"Bad state: "+this.a}}
A.fd.prototype={
l(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.fg(s)+"."}}
A.fG.prototype={
l(a){return"Out of Memory"},
gbi(){return null},
$iR:1}
A.ef.prototype={
l(a){return"Stack Overflow"},
gbi(){return null},
$iR:1}
A.jU.prototype={
l(a){return"Exception: "+this.a}}
A.h.prototype={
l(a){var s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=""!==h?"FormatException: "+h:"FormatException",f=this.c,e=this.b
if(typeof e=="string"){if(f!=null)s=f<0||f>e.length
else s=!1
if(s)f=null
if(f==null){if(e.length>78)e=B.e.a7(e,0,75)+"..."
return g+"\n"+e}for(r=e.length,q=1,p=0,o=!1,n=0;n<f;++n){if(!(n<r))return A.a(e,n)
m=e.charCodeAt(n)
if(m===10){if(p!==n||!o)++q
p=n+1
o=!1}else if(m===13){++q
p=n+1
o=!0}}g=q>1?g+(" (at line "+q+", character "+(f-p+1)+")\n"):g+(" (at character "+(f+1)+")\n")
for(n=f;n<r;++n){if(!(n>=0))return A.a(e,n)
m=e.charCodeAt(n)
if(m===10||m===13){r=n
break}}l=""
if(r-p>78){k="..."
if(f-p<75){j=p+75
i=p}else{if(r-f<75){i=r-75
j=r
k=""}else{i=f-36
j=f+36}l="..."}}else{j=r
i=p
k=""}return g+l+B.e.a7(e,i,j)+k+"\n"+B.e.U(" ",f-i+l.length)+"^\n"}else return f!=null?g+(" (at offset "+A.G(f)+")"):g}}
A.fp.prototype={
gbi(){return null},
l(a){return"IntegerDivisionByZeroException"},
$iR:1,
$ibq:1}
A.l.prototype={
fC(a,b,c){var s=A.q(this)
return A.qj(this,s.P(c).h("1(l.E)").a(b),s.h("l.E"),c)},
bw(a,b,c,d){var s,r
d.a(b)
A.q(this).P(d).h("1(1,l.E)").a(c)
for(s=this.gE(this),r=b;s.u();)r=c.$2(r,s.gD())
return r},
bz(a,b){var s=A.q(this).h("l.E")
if(b)s=A.aT(this,s)
else{s=A.aT(this,s)
s.$flags=1
s=s}return s},
fN(a){return this.bz(0,!0)},
gj(a){var s,r=this.gE(this)
for(s=0;r.u();)++s
return s},
gT(a){return!this.gE(this).u()},
gaT(a){return!this.gT(this)},
aJ(a,b){return A.nE(this,b,A.q(this).h("l.E"))},
gak(a){var s,r=this.gE(this)
if(!r.u())throw A.b(A.bZ())
s=r.gD()
if(r.u())throw A.b(A.lN())
return s},
a2(a,b){var s,r
A.aD(b,"index")
s=this.gE(this)
for(r=b;s.u();){if(r===0)return s.gD();--r}throw A.b(A.ig(b,b-r,this,"index"))},
l(a){return A.q9(this,"(",")")}}
A.aB.prototype={
l(a){return"MapEntry("+A.G(this.a)+": "+A.G(this.b)+")"}}
A.au.prototype={
gL(a){return A.F.prototype.gL.call(this,0)},
l(a){return"null"}}
A.F.prototype={$iF:1,
a4(a,b){return this===b},
gL(a){return A.e8(this)},
l(a){return"Instance of '"+A.fJ(this)+"'"},
gX(a){return A.uW(this)},
toString(){return this.l(this)}}
A.hp.prototype={
l(a){return""},
$ic6:1}
A.iD.prototype={
gjc(){var s,r=this.b
if(r==null)r=$.lY.$0()
s=r-this.a
if($.mN()===1000)return s
return B.a.q(s,1000)}}
A.fM.prototype={
gD(){return this.d},
u(){var s,r,q,p=this,o=p.b=p.c,n=p.a,m=n.length
if(o===m){p.d=-1
return!1}if(!(o<m))return A.a(n,o)
s=n.charCodeAt(o)
r=o+1
if((s&64512)===55296&&r<m){if(!(r<m))return A.a(n,r)
q=n.charCodeAt(r)
if((q&64512)===56320){p.c=r+1
p.d=A.rQ(s,q)
return!0}}p.c=r
p.d=s
return!0},
$iN:1}
A.bp.prototype={
gj(a){return this.a.length},
l(a){var s=this.a
return s.charCodeAt(0)==0?s:s},
$iqy:1}
A.is.prototype={
l(a){return"Promise was rejected with a value of `"+(this.a?"undefined":"null")+"`."}}
A.ls.prototype={
$1(a){return this.a.cd(this.b.h("0/?").a(a))},
$S:5}
A.lt.prototype={
$1(a){if(a==null)return this.a.dA(new A.is(a===undefined))
return this.a.dA(a)},
$S:5}
A.hb.prototype={
hh(){var s=self.crypto
if(s!=null)if(s.getRandomValues!=null)return
throw A.b(A.br("No source of cryptographically secure random numbers available."))},
fG(a){var s,r,q,p,o,n,m,l,k=null
if(a<=0||a>4294967296)throw A.b(new A.bI(k,k,!1,k,k,"max must be in range 0 < max \u2264 2^32, was "+a))
if(a>255)if(a>65535)s=a>16777215?4:3
else s=2
else s=1
r=this.a
r.$flags&2&&A.c(r,11)
r.setUint32(0,0,!1)
q=4-s
p=A.A(Math.pow(256,s))
for(o=a-1,n=(a&o)===0;;){crypto.getRandomValues(J.ck(B.Y.gR(r),q,s))
m=r.getUint32(0,!1)
if(n)return(m&o)>>>0
l=m%a
if(m-l+a<p)return l}},
$iqt:1}
A.ff.prototype={}
A.ie.prototype={
hb(a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this,a0=a1.length
for(s=0;s<a0;++s){r=a1[s]
if(r>a.b)a.b=r
if(r<a.c)a.c=r}r=a.b
if(r>15)throw A.b(B.bp)
q=r+1
p=new Uint16Array(q)
for(o=0;o<a0;++o){n=a1[o]
if(n!==0){if(!(n>=0&&n<q))return A.a(p,n)
m=p[n]
if(!(n<q))return A.a(p,n)
p[n]=m+1}}for(l=1,k=1;k<=r;++k){l=(l<<1>>>0)-p[k]
if(l<0)throw A.b(B.cQ)}if(l>0)q=r>(a2?0:1)
else q=!1
if(q)throw A.b(B.cs)
j=B.a.m(1,r)
r=a.a=new Uint32Array(j)
for(q=a.b,m=a1.length,i=1,h=0,g=2;i<=q;){for(f=i<<16,s=0;s<a0;++s){if(!(s<m))return A.a(a1,s)
if(a1[s]===i){for(e=h,d=0,c=0;c<i;++c){d=(d<<1|e&1)>>>0
e=e>>>1}for(b=(f|s)>>>0,c=d;c<j;c+=g){if(!(c>=0&&c<j))return A.a(r,c)
r[c]=b}++h}}++i
h=h<<1>>>0
g=g<<1>>>0}}}
A.iK.prototype={}
A.kr.prototype={
j7(a,b,c,d,e){var s,r=e,q=a.a
a.a=B.G
try{s=A.oP("zlib",e,r,new A.ks(this,a,b,e,!1))
return s}finally{a.sdz(q)}},
hD(a,b,c,d){var s,r,q,p,o,n,m,l,k,j="Invalid zlib checksum",i=a.c,h=a.d
h===$&&A.e()
if(i>=h)return!1
A:{s=null
h=a.b
if((h==null?0:h.length-i)<2)return!1
h.toString
r=a.c=i+1
q=h.length
if(!(i>=0&&i<q))return A.a(h,i)
p=h[i]
i=a.c=r+1
if(!(r>=0&&r<q))return A.a(h,r)
o=h[r]
if((p&15)!==8)return!1
if(p>>>4>7)return!1
if(B.a.A(p*256+o,31)!==0)return!1
if((o>>>5&1)!==0){a.dS()
return!1}n=b instanceof A.bc&&b.b===0
h=n?b:null
r=null
q=a.b
i=q==null?0:q.length-i
if(i>=0&&i<8192)i=i<16?64:i*4
else i=r
if(h==null){if(i==null)i=32768
i=new A.bc(new Uint8Array(i),B.n)}else i=h
m=new A.fl(a,i,!0)
m.eG()
l=m.c.b_()
if(n){if(!m.f)return!1
i=a.b
if((i==null?0:i.length-a.c)<4)return!1
k=a.dS()
if(c&&k!==A.my(l,1))throw A.b(A.lG(j))
break A}if(!m.f){b.aq(l)
return!1}i=a.b
if((i==null?0:i.length-a.c)<4){b.aq(l)
return!1}k=a.dS()
if(c)if(k!==A.my(l,1)){b.aq(l)
throw A.b(A.lG(j))}s=l
break A}if(s!=null)b.aq(s)
return!0}}
A.ks.prototype={
$0(){var s=this
return s.a.hD(s.b,s.c,s.d,s.e)},
$S:7}
A.iM.prototype={}
A.kt.prototype={
jj(a,b,c,d,e){var s=b.a
b.a=B.G
try{this.iU(a,b,c,e)}finally{b.sdz(s)}},
iU(a,b,c,d){var s,r,q,p,o,n,m,l,k,j
if(d===8)s=9
else s=d==null?15:d
r=(s-8<<4|8)>>>0
b.K(r)
q=r*256
for(p=0;o=(p|0)>>>0,B.a.A(q+o,31)!==0;)++p
b.K(o)
n=a.c
m=A.uU(a)
a.c=n
o=d==null?15:d
l=a.gj(0)
A.q4(a,l,6,b,o)
o=m&255
l=m>>>24&255
k=m>>>16&255
j=m>>>8&255
if(b.a===B.G){b.K(l)
b.K(k)
b.K(j)
b.K(o)}else{b.K(o)
b.K(j)
b.K(k)
b.K(l)}}}
A.db.prototype={
eA(){return"_DeflateFlushMode."+this.b}}
A.ic.prototype={
i6(a,b,c){var s,r,q,p,o,n,m=this
if(c===8)c=9
s=!0
if(c>=9)if(c<=15)s=a>9
if(s)throw A.b(A.K("Invalid Deflate parameters",null))
r=m.i_(a)
if(r==null)return!1
$.bl.b=r
m.p1=new Uint16Array(1146)
m.p2=new Uint16Array(122)
m.p3=new Uint16Array(78)
if(b!=null&&b>=0){s=b+262
q=9
for(;;){if(!(q<c&&B.a.B(1,q)<=s))break;++q}s=b+2
p=10
for(;;){if(!(p<14&&B.a.B(1,p)<s))break;++p}o=p
c=q}else o=14
m.as=c
s=m.Q=B.a.B(1,c)
m.at=s-1
m.db=15
m.cy=32768
m.dx=32767
m.dy=5
m.ax=new Uint8Array(s*2)
m.ch=new Uint16Array(s)
m.CW=new Uint16Array(32768)
s=m.y1=B.a.B(1,o)
n=s*4
m.f=new Uint8Array(n)
m.r=n
m.cn=s
m.xr=3*s
m.k4=a
m.w=m.x=m.ok=0
m.c=113
m.d=0
s=m.p4
s.a=m.p1
s.c=$.pr()
s=m.R8
s.a=m.p2
s.c=$.pq()
s=m.RG
s.a=m.p3
s.c=$.pp()
m.ao=m.an=0
m.bL=8
m.eH()
m.ay=2*m.Q
m.k2=m.fr=m.id=0
m.fx=m.k3=2
m.cx=m.go=0
return!0},
hI(a){var s,r,q,p,o=this,n=o.x
n===$&&A.e()
if(n!==0)o.d6()
n=o.a
s=n.c
n=n.d
n===$&&A.e()
r=!0
if(s>=n){n=o.k2
n===$&&A.e()
if(n===0)n=a!==B.P&&o.c!==666
else n=r}else n=r
if(n){switch($.bl.a9().e){case 0:q=o.hL(a)
break
case 1:q=o.hJ(a)
break
case 2:q=o.hK(a)
break
default:q=-1
break}n=q===2
if(n||q===3)o.c=666
if(q===0||n)return 0
if(q===1){if(a===B.f_){o.Y(2,3)
n=$.lz()
o.bn(256,n)
o.fk()
s=o.bL
s===$&&A.e()
r=o.ao
r===$&&A.e()
if(1+s+10-r<9){o.Y(2,3)
o.bn(256,n)
o.fk()}o.bL=7}else{o.fe(0,0,!1)
if(a===B.f0){n=o.cy
n===$&&A.e()
s=o.CW
p=0
for(;p<n;++p){s===$&&A.e()
s.$flags&2&&A.c(s)
if(!(p<s.length))return A.a(s,p)
s[p]=0}}}o.d6()}}if(a!==B.I)return 0
return 1},
eH(){var s=this,r=s.p1
r===$&&A.e()
B.D.O(r,0,572,0)
r=s.p2
r===$&&A.e()
B.D.O(r,0,60,0)
r=s.p3
r===$&&A.e()
B.D.O(r,0,38,0)
r=s.p1
r.$flags&2&&A.c(r)
r[512]=1
s.y2=s.co=s.aN=s.bu=0},
df(a,b){var s,r,q,p,o,n,m=this.ry
if(!(b>=0&&b<573))return A.a(m,b)
s=m[b]
r=b<<1>>>0
q=m.$flags|0
p=this.x2
for(;;){o=this.to
o===$&&A.e()
if(!(r<=o))break
if(r<o){o=r+1
if(!(o>=0&&o<573))return A.a(m,o)
o=m[o]
if(!(r>=0&&r<573))return A.a(m,r)
o=A.nj(a,o,m[r],p)}else o=!1
if(o)++r
if(!(r>=0&&r<573))return A.a(m,r)
if(A.nj(a,s,m[r],p))break
o=m[r]
q&2&&A.c(m)
if(!(b>=0&&b<573))return A.a(m,b)
m[b]=o
n=r<<1>>>0
b=r
r=n}q&2&&A.c(m)
if(!(b>=0&&b<573))return A.a(m,b)
m[b]=s},
f2(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=a.length
if(1>=h)return A.a(a,1)
s=a[1]
if(s===0){r=138
q=3}else{r=7
q=4}p=(b+1)*2+1
a.$flags&2&&A.c(a)
if(!(p>=0&&p<h))return A.a(a,p)
a[p]=65535
for(p=this.p3,o=0,n=-1,m=0;o<=b;s=k){++o
l=o*2+1
if(!(l<h))return A.a(a,l)
k=a[l];++m
if(m<r&&s===k)continue
else{j=3
if(m<q){p===$&&A.e()
l=s*2
if(!(l<78))return A.a(p,l)
i=p[l]
p.$flags&2&&A.c(p)
p[l]=i+m}else if(s!==0){if(s!==n){p===$&&A.e()
l=s*2
if(!(l<78))return A.a(p,l)
i=p[l]
p.$flags&2&&A.c(p)
p[l]=i+1}p===$&&A.e()
l=p[32]
p.$flags&2&&A.c(p)
p[32]=l+1}else if(m<=10){p===$&&A.e()
l=p[34]
p.$flags&2&&A.c(p)
p[34]=l+1}else{p===$&&A.e()
l=p[36]
p.$flags&2&&A.c(p)
p[36]=l+1}}if(k===0){q=j
r=138}else if(s===k){q=j
r=6}else{r=7
q=4}n=s
m=0}},
hq(){var s,r,q=this,p=q.p1
p===$&&A.e()
s=q.p4.b
s===$&&A.e()
q.f2(p,s)
s=q.p2
s===$&&A.e()
p=q.R8.b
p===$&&A.e()
q.f2(s,p)
q.RG.cV(q)
for(r=18;r>=3;--r){p=q.p3
p===$&&A.e()
s=$.mU()
if(!(r<s.length))return A.a(s,r)
s=s[r]*2+1
if(!(s<78))return A.a(p,s)
if(p[s]!==0)break}p=q.aN
p===$&&A.e()
q.aN=p+(3*(r+1)+5+5+4)
return r},
iG(a,b,c){var s,r,q,p,o=this
o.Y(a-257,5)
s=b-1
o.Y(s,5)
o.Y(c-4,4)
for(r=0;r<c;++r){q=o.p3
q===$&&A.e()
p=$.mU()
if(!(r<p.length))return A.a(p,r)
p=p[r]*2+1
if(!(p<78))return A.a(q,p)
o.Y(q[p],3)}q=o.p1
q===$&&A.e()
o.f3(q,a-1)
q=o.p2
q===$&&A.e()
o.f3(q,s)},
f3(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=a.length
if(1>=f)return A.a(a,1)
s=a[1]
if(s===0){r=138
q=3}else{r=7
q=4}for(p=0,o=-1,n=0;p<=b;s=l){++p
m=p*2+1
if(!(m<f))return A.a(a,m)
l=a[m];++n
if(n<r&&s===l)continue
else{k=3
if(n<q){m=s*2
j=m+1
do{i=g.p3
i===$&&A.e()
if(!(m<78))return A.a(i,m)
h=i[m]
if(!(j<78))return A.a(i,j)
g.Y(h&65535,i[j]&65535)}while(--n,n!==0)}else if(s!==0){if(s!==o){m=g.p3
m===$&&A.e()
j=s*2
if(!(j<78))return A.a(m,j)
i=m[j];++j
if(!(j<78))return A.a(m,j)
g.Y(i&65535,m[j]&65535);--n}m=g.p3
m===$&&A.e()
g.Y(m[32]&65535,m[33]&65535)
g.Y(n-3,2)}else{m=g.p3
if(n<=10){m===$&&A.e()
g.Y(m[34]&65535,m[35]&65535)
g.Y(n-3,3)}else{m===$&&A.e()
g.Y(m[36]&65535,m[37]&65535)
g.Y(n-11,7)}}}if(l===0){q=k
r=138}else if(s===l){q=k
r=6}else{r=7
q=4}o=s
n=0}},
ix(a,b,c){var s,r,q=this
if(c===0)return
s=q.f
s===$&&A.e()
r=q.x
r===$&&A.e()
B.d.F(s,r,r+c,a,b)
q.x=q.x+c},
au(a){var s,r=this.f
r===$&&A.e()
s=this.x
s===$&&A.e()
this.x=s+1
r.$flags&2&&A.c(r)
if(!(s>=0&&s<r.length))return A.a(r,s)
r[s]=a},
bn(a,b){var s,r=a*2,q=b.length
if(!(r<q))return A.a(b,r)
s=b[r];++r
if(!(r<q))return A.a(b,r)
this.Y(s&65535,b[r]&65535)},
Y(a,b){var s,r=this,q=r.ao
q===$&&A.e()
s=r.an
if(q>16-b){s===$&&A.e()
q=r.an=(s|B.a.m(a,q)&65535)>>>0
r.au(q)
r.au(A.aK(q,8))
r.an=A.aK(a,16-r.ao)
r.ao=r.ao+(b-16)}else{s===$&&A.e()
r.an=(s|B.a.m(a,q)&65535)>>>0
r.ao=q+b}},
bH(a,b){var s,r,q,p,o,n=this,m=n.f
m===$&&A.e()
s=n.cn
s===$&&A.e()
r=n.y2
r===$&&A.e()
r=s+r*2
s=A.aK(a,8)
m.$flags&2&&A.c(m)
if(!(r<m.length))return A.a(m,r)
m[r]=s
s=n.f
r=n.cn
m=n.y2
r=r+m*2+1
s.$flags&2&&A.c(s)
q=s.length
if(!(r<q))return A.a(s,r)
s[r]=a
r=n.xr
r===$&&A.e()
r+=m
if(!(r<q))return A.a(s,r)
s[r]=b
n.y2=m+1
if(a===0){m=n.p1
m===$&&A.e()
s=b*2
if(!(s>=0&&s<1146))return A.a(m,s)
r=m[s]
m.$flags&2&&A.c(m)
m[s]=r+1}else{m=n.co
m===$&&A.e()
n.co=m+1
m=n.p1
m===$&&A.e()
s=$.mW()
if(!(b>=0&&b<s.length))return A.a(s,b)
s=(s[b]+256+1)*2
if(!(s<1146))return A.a(m,s)
r=m[s]
m.$flags&2&&A.c(m)
m[s]=r+1
r=n.p2
r===$&&A.e()
s=A.o1(a-1)*2
if(!(s<122))return A.a(r,s)
m=r[s]
r.$flags&2&&A.c(r)
r[s]=m+1}m=n.y2
if((m&8191)===0){s=n.k4
s===$&&A.e()
s=s>2}else s=!1
if(s){p=m*8
m=n.id
m===$&&A.e()
s=n.fr
s===$&&A.e()
for(o=0;o<30;++o){r=n.p2
r===$&&A.e()
q=o*2
if(!(q<122))return A.a(r,q)
q=r[q]
r=$.ly()
if(!(o<r.length))return A.a(r,o)
p+=q*(5+r[o])}p=A.aK(p,3)
r=n.co
r===$&&A.e()
q=n.y2
if(r<q/2&&p<(m-s)/2)return!0
m=q}s=n.y1
s===$&&A.e()
return m===s-1},
el(a,b){var s,r,q,p,o,n,m,l,k=this,j=k.y2
j===$&&A.e()
if(j!==0){s=0
do{j=k.f
j===$&&A.e()
r=k.cn
r===$&&A.e()
r+=s*2
q=j.length
if(!(r<q))return A.a(j,r)
p=j[r];++r
if(!(r<q))return A.a(j,r)
o=p<<8&65280|j[r]&255
r=k.xr
r===$&&A.e()
r+=s
if(!(r<q))return A.a(j,r)
n=j[r]&255;++s
if(o===0)k.bn(n,a)
else{j=$.mW()
if(!(n<j.length))return A.a(j,n)
m=j[n]
k.bn(m+256+1,a)
j=$.mV()
if(!(m<j.length))return A.a(j,m)
l=j[m]
if(l!==0){j=$.pn()
if(!(m<j.length))return A.a(j,m)
k.Y(n-j[m],l)}--o
m=A.o1(o)
k.bn(m,b)
j=$.ly()
if(!(m<j.length))return A.a(j,m)
l=j[m]
if(l!==0){j=$.pm()
if(!(m<j.length))return A.a(j,m)
k.Y(o-j[m],l)}}}while(s<k.y2)}k.bn(256,a)
if(513>=a.length)return A.a(a,513)
k.bL=a[513]},
fZ(){var s,r,q,p,o
for(s=this.p1,r=0,q=0;r<7;){s===$&&A.e()
p=r*2
if(!(p<1146))return A.a(s,p)
q+=s[p];++r}for(o=0;r<128;){s===$&&A.e()
p=r*2
if(!(p<1146))return A.a(s,p)
o+=s[p];++r}while(r<256){s===$&&A.e()
p=r*2
if(!(p<1146))return A.a(s,p)
q+=s[p];++r}this.y=q>A.aK(o,2)?0:1},
fk(){var s=this,r=s.ao
r===$&&A.e()
if(r===16){r=s.an
r===$&&A.e()
s.au(r)
s.au(A.aK(r,8))
s.ao=s.an=0}else if(r>=8){r=s.an
r===$&&A.e()
s.au(r)
s.an=A.aK(s.an,8)
s.ao=s.ao-8}},
ee(){var s=this,r=s.ao
r===$&&A.e()
if(r>8){r=s.an
r===$&&A.e()
s.au(r)
s.au(A.aK(r,8))}else if(r>0){r=s.an
r===$&&A.e()
s.au(r)}s.ao=s.an=0},
b2(a){var s,r,q,p,o,n=this,m=n.fr
m===$&&A.e()
if(m>=0)s=m
else s=-1
r=n.id
r===$&&A.e()
m=r-m
r=n.k4
r===$&&A.e()
if(r>0){if(n.y===2)n.fZ()
n.p4.cV(n)
n.R8.cV(n)
q=n.hq()
r=n.aN
r===$&&A.e()
p=A.aK(r+3+7,3)
r=n.bu
r===$&&A.e()
o=A.aK(r+3+7,3)
if(o<=p)p=o}else{o=m+5
p=o
q=0}if(m+4<=p&&s!==-1)n.fe(s,m,a)
else if(o===p){n.Y(2+(a?1:0),3)
n.el($.lz(),$.mX())}else{n.Y(4+(a?1:0),3)
m=n.p4.b
m===$&&A.e()
s=n.R8.b
s===$&&A.e()
n.iG(m+1,s+1,q+1)
s=n.p1
s===$&&A.e()
m=n.p2
m===$&&A.e()
n.el(s,m)}n.eH()
if(a)n.ee()
n.fr=n.id
n.d6()},
hL(a){var s,r,q,p,o,n=this,m=n.r
m===$&&A.e()
s=m-5
s=65535>s?s:65535
for(m=a===B.P;;){r=n.k2
r===$&&A.e()
if(r<=1){n.d2()
r=n.k2
q=r===0
if(q&&m)return 0
if(q)break}q=n.id
q===$&&A.e()
r=n.id=q+r
n.k2=0
q=n.fr
q===$&&A.e()
p=q+s
if(r>=p){n.k2=r-p
n.id=p
n.b2(!1)}r=n.id
q=n.fr
o=n.Q
o===$&&A.e()
if(r-q>=o-262)n.b2(!1)}m=a===B.I
n.b2(m)
return m?3:1},
fe(a,b,c){var s,r=this
r.Y(c?1:0,3)
r.ee()
r.bL=8
r.au(b)
r.au(A.aK(b,8))
s=(~b>>>0)+65536&65535
r.au(s)
r.au(A.aK(s,8))
s=r.ax
s===$&&A.e()
r.ix(s,a,b)},
d2(){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=h.a
do{s=h.ay
s===$&&A.e()
r=h.k2
r===$&&A.e()
q=h.id
q===$&&A.e()
p=s-r-q
if(p===0&&q===0&&r===0){s=h.Q
s===$&&A.e()
p=s}else{s=h.Q
s===$&&A.e()
if(q>=s+s-262){r=h.ax
r===$&&A.e()
B.d.F(r,0,s,r,s)
s=h.k1
o=h.Q
h.k1=s-o
h.id=h.id-o
s=h.fr
s===$&&A.e()
h.fr=s-o
s=h.cy
s===$&&A.e()
r=h.CW
r===$&&A.e()
q=r.length
n=r.$flags|0
m=s
l=m
do{--m
if(!(m>=0&&m<q))return A.a(r,m)
k=r[m]&65535
s=k>=o?k-o:0
n&2&&A.c(r)
r[m]=s}while(--l,l!==0)
s=h.ch
s===$&&A.e()
r=s.length
q=s.$flags|0
m=o
l=m
do{--m
if(!(m>=0&&m<r))return A.a(s,m)
k=s[m]&65535
n=k>=o?k-o:0
q&2&&A.c(s)
s[m]=n}while(--l,l!==0)
p+=o}}s=g.c
r=g.d
r===$&&A.e()
if(s>=r)return
s=h.ax
s===$&&A.e()
l=h.iy(s,h.id+h.k2,p)
s=h.k2=h.k2+l
if(s>=3){r=h.ax
q=h.id
n=r.length
if(q>>>0!==q||q>=n)return A.a(r,q)
j=r[q]&255
h.cx=j
i=h.dy
i===$&&A.e()
i=B.a.m(j,i);++q
if(!(q<n))return A.a(r,q)
q=r[q]
r=h.dx
r===$&&A.e()
h.cx=((i^q&255)&r)>>>0}}while(s<262&&!(g.c>=g.d))},
hJ(a){var s,r,q,p,o,n,m,l,k,j,i,h=this
for(s=a===B.P,r=$.bl.a,q=0;;){p=h.k2
p===$&&A.e()
if(p<262){h.d2()
p=h.k2
if(p<262&&s)return 0
if(p===0)break}if(p>=3){p=h.cx
p===$&&A.e()
o=h.dy
o===$&&A.e()
o=B.a.m(p,o)
p=h.ax
p===$&&A.e()
n=h.id
n===$&&A.e()
m=n+2
if(!(m>=0&&m<p.length))return A.a(p,m)
m=p[m]
p=h.dx
p===$&&A.e()
p=((o^m&255)&p)>>>0
h.cx=p
m=h.CW
m===$&&A.e()
if(!(p<m.length))return A.a(m,p)
o=m[p]
q=o&65535
l=h.ch
l===$&&A.e()
k=h.at
k===$&&A.e()
k=(n&k)>>>0
l.$flags&2&&A.c(l)
if(!(k>=0&&k<l.length))return A.a(l,k)
l[k]=o
m.$flags&2&&A.c(m)
m[p]=n}if(q!==0){p=h.id
p===$&&A.e()
o=h.Q
o===$&&A.e()
o=(p-q&65535)<=o-262
p=o}else p=!1
if(p){p=h.ok
p===$&&A.e()
if(p!==2)h.fx=h.eM(q)}p=h.fx
p===$&&A.e()
o=h.id
if(p>=3){o===$&&A.e()
j=h.bH(o-h.k1,p-3)
p=h.k2
o=h.fx
p-=o
h.k2=p
n=$.bl.b
if(n===$.bl)A.d(A.il(r))
if(o<=n.b&&p>=3){p=h.fx=o-1
do{o=h.id=h.id+1
n=h.cx
n===$&&A.e()
m=h.dy
m===$&&A.e()
m=B.a.m(n,m)
n=h.ax
n===$&&A.e()
l=o+2
if(!(l>=0&&l<n.length))return A.a(n,l)
l=n[l]
n=h.dx
n===$&&A.e()
n=((m^l&255)&n)>>>0
h.cx=n
l=h.CW
l===$&&A.e()
if(!(n<l.length))return A.a(l,n)
m=l[n]
q=m&65535
k=h.ch
k===$&&A.e()
i=h.at
i===$&&A.e()
i=(o&i)>>>0
k.$flags&2&&A.c(k)
if(!(i>=0&&i<k.length))return A.a(k,i)
k[i]=m
l.$flags&2&&A.c(l)
l[n]=o}while(p=h.fx=p-1,p!==0)
h.id=o+1}else{p=h.id=h.id+o
h.fx=0
o=h.ax
o===$&&A.e()
n=o.length
if(!(p>=0&&p<n))return A.a(o,p)
m=o[p]&255
h.cx=m
l=h.dy
l===$&&A.e()
l=B.a.m(m,l);++p
if(!(p<n))return A.a(o,p)
p=o[p]
o=h.dx
o===$&&A.e()
h.cx=((l^p&255)&o)>>>0}}else{p=h.ax
p===$&&A.e()
o===$&&A.e()
if(!(o>=0&&o<p.length))return A.a(p,o)
j=h.bH(0,p[o]&255)
h.k2=h.k2-1
h.id=h.id+1}if(j)h.b2(!1)}s=a===B.I
h.b2(s)
return s?3:1},
hK(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
for(s=a===B.P,r=$.bl.a,q=0;;){p=g.k2
p===$&&A.e()
if(p<262){g.d2()
p=g.k2
if(p<262&&s)return 0
if(p===0)break}if(p>=3){p=g.cx
p===$&&A.e()
o=g.dy
o===$&&A.e()
o=B.a.m(p,o)
p=g.ax
p===$&&A.e()
n=g.id
n===$&&A.e()
m=n+2
if(!(m>=0&&m<p.length))return A.a(p,m)
m=p[m]
p=g.dx
p===$&&A.e()
p=((o^m&255)&p)>>>0
g.cx=p
m=g.CW
m===$&&A.e()
if(!(p<m.length))return A.a(m,p)
o=m[p]
q=o&65535
l=g.ch
l===$&&A.e()
k=g.at
k===$&&A.e()
k=(n&k)>>>0
l.$flags&2&&A.c(l)
if(!(k>=0&&k<l.length))return A.a(l,k)
l[k]=o
m.$flags&2&&A.c(m)
m[p]=n}p=g.fx
p===$&&A.e()
g.k3=p
g.fy=g.k1
g.fx=2
o=!1
if(q!==0){n=$.bl.b
if(n===$.bl)A.d(A.il(r))
if(p<n.b){p=g.id
p===$&&A.e()
o=g.Q
o===$&&A.e()
o=(p-q&65535)<=o-262
p=o}else p=o}else p=o
o=2
if(p){p=g.ok
p===$&&A.e()
if(p!==2){p=g.eM(q)
g.fx=p}else p=o
n=!1
if(p<=5)if(g.ok!==1){if(p===3){n=g.id
n===$&&A.e()
n=n-g.k1>4096}}else n=!0
if(n){g.fx=2
p=o}}else p=o
o=g.k3
if(o>=3&&p<=o){p=g.id
p===$&&A.e()
j=p+g.k2-3
i=g.bH(p-1-g.fy,o-3)
o=g.k2
p=g.k3
g.k2=o-(p-1)
p=g.k3=p-2
do{o=g.id=g.id+1
if(o<=j){n=g.cx
n===$&&A.e()
m=g.dy
m===$&&A.e()
m=B.a.m(n,m)
n=g.ax
n===$&&A.e()
l=o+2
if(!(l>=0&&l<n.length))return A.a(n,l)
l=n[l]
n=g.dx
n===$&&A.e()
n=((m^l&255)&n)>>>0
g.cx=n
l=g.CW
l===$&&A.e()
if(!(n<l.length))return A.a(l,n)
m=l[n]
q=m&65535
k=g.ch
k===$&&A.e()
h=g.at
h===$&&A.e()
h=(o&h)>>>0
k.$flags&2&&A.c(k)
if(!(h>=0&&h<k.length))return A.a(k,h)
k[h]=m
l.$flags&2&&A.c(l)
l[n]=o}}while(p=g.k3=p-1,p!==0)
g.go=0
g.fx=2
g.id=o+1
if(i)g.b2(!1)}else{p=g.go
p===$&&A.e()
if(p!==0){p=g.ax
p===$&&A.e()
o=g.id
o===$&&A.e();--o
if(!(o>=0&&o<p.length))return A.a(p,o)
if(g.bH(0,p[o]&255))g.b2(!1)
g.id=g.id+1
g.k2=g.k2-1}else{g.go=1
p=g.id
p===$&&A.e()
g.id=p+1
g.k2=g.k2-1}}}s=g.go
s===$&&A.e()
if(s!==0){s=g.ax
s===$&&A.e()
r=g.id
r===$&&A.e();--r
if(!(r>=0&&r<s.length))return A.a(s,r)
g.bH(0,s[r]&255)
g.go=0}s=a===B.I
g.b2(s)
return s?3:1},
eM(a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this,a=$.bl.a9().d,a0=b.id
a0===$&&A.e()
s=b.k3
s===$&&A.e()
r=b.Q
r===$&&A.e()
r-=262
q=a0>r?a0-r:0
p=$.bl.a9().c
r=b.at
r===$&&A.e()
o=b.ax
o===$&&A.e()
n=b.ch
n===$&&A.e()
m=b.id+258
l=a0+s
k=l-1
j=o.length
if(!(k>=0&&k<j))return A.a(o,k)
i=o[k]
if(!(l>=0&&l<j))return A.a(o,l)
h=o[l]
if(b.k3>=$.bl.a9().a)a=a>>>2
l=b.k2
l===$&&A.e()
if(p>l)p=l
l=n.length
g=m-258
f=s
e=a0
do{A:{a0=a1+f
if(!(a0>=0&&a0<j))return A.a(o,a0)
s=!0
if(o[a0]===h){--a0
if(!(a0>=0))return A.a(o,a0)
if(o[a0]===i){if(!(a1>=0&&a1<j))return A.a(o,a1)
a0=o[a1]
if(!(e>=0&&e<j))return A.a(o,e)
if(a0===o[e]){d=a1+1
if(!(d<j))return A.a(o,d)
a0=o[d]
s=e+1
if(!(s<j))return A.a(o,s)
s=a0!==o[s]
a0=s}else{a0=s
d=a1}}else{a0=s
d=a1}}else{a0=s
d=a1}if(a0)break A
e+=2;++d
do{++e
if(!(e>=0&&e<j))return A.a(o,e)
a0=o[e];++d
if(!(d>=0&&d<j))return A.a(o,d)
s=!1
if(a0===o[d]){++e
if(!(e<j))return A.a(o,e)
a0=o[e];++d
if(!(d<j))return A.a(o,d)
if(a0===o[d]){++e
if(!(e<j))return A.a(o,e)
a0=o[e];++d
if(!(d<j))return A.a(o,d)
if(a0===o[d]){++e
if(!(e<j))return A.a(o,e)
a0=o[e];++d
if(!(d<j))return A.a(o,d)
if(a0===o[d]){++e
if(!(e<j))return A.a(o,e)
a0=o[e];++d
if(!(d<j))return A.a(o,d)
if(a0===o[d]){++e
if(!(e<j))return A.a(o,e)
a0=o[e];++d
if(!(d<j))return A.a(o,d)
if(a0===o[d]){++e
if(!(e<j))return A.a(o,e)
a0=o[e];++d
if(!(d<j))return A.a(o,d)
if(a0===o[d]){++e
if(!(e<j))return A.a(o,e)
a0=o[e];++d
if(!(d<j))return A.a(o,d)
a0=a0===o[d]&&e<m}else a0=s}else a0=s}else a0=s}else a0=s}else a0=s}else a0=s}else a0=s}while(a0)
c=258-(m-e)
if(c>f){b.k1=a1
if(c>=p){f=c
break}a0=g+c
s=a0-1
if(!(s>=0&&s<j))return A.a(o,s)
i=o[s]
if(!(a0<j))return A.a(o,a0)
h=o[a0]
f=c}e=g}a0=a1&r
if(!(a0>=0&&a0<l))return A.a(n,a0)
a1=n[a0]&65535
if(a1>q){--a
a0=a!==0}else a0=!1}while(a0)
a0=b.k2
if(f<=a0)return f
return a0},
iy(a,b,c){var s,r,q,p,o,n,m=this
if(c!==0){s=m.a
r=s.c
s=s.d
s===$&&A.e()
s=r>=s}else s=!0
if(s)return 0
q=m.a.dR(c)
p=q.gj(0)
if(p===0)return 0
o=q.fO()
n=o.length
if(p>n)p=n
B.d.H(a,b,b+p,o)
m.e+=p
m.d=A.mz(o,m.d)
return p},
d6(){var s,r=this,q=r.x
q===$&&A.e()
s=r.f
s===$&&A.e()
r.b.b8(s,q)
s=r.w
s===$&&A.e()
r.w=s+q
q=r.x-q
r.x=q
if(q===0)r.w=0},
i_(a){switch(a){case 0:return new A.b3(0,0,0,0,0)
case 1:return new A.b3(4,4,8,4,1)
case 2:return new A.b3(4,5,16,8,1)
case 3:return new A.b3(4,6,32,32,1)
case 4:return new A.b3(4,4,16,16,2)
case 5:return new A.b3(8,16,32,32,2)
case 6:return new A.b3(8,16,128,128,2)
case 7:return new A.b3(8,32,128,256,2)
case 8:return new A.b3(32,128,258,1024,2)
case 9:return new A.b3(32,258,258,4096,2)}return null}}
A.b3.prototype={}
A.k7.prototype={
hY(a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2=this,a3=a2.a
a3===$&&A.e()
s=a2.c
s===$&&A.e()
r=s.a
q=s.b
p=s.c
o=s.e
for(s=a4.rx,n=s.$flags|0,m=0;m<=15;++m){n&2&&A.c(s)
s[m]=0}l=a4.ry
k=a4.x1
k===$&&A.e()
if(!(k>=0&&k<573))return A.a(l,k)
j=l[k]*2+1
a3.$flags&2&&A.c(a3)
i=a3.length
if(!(j>=0&&j<i))return A.a(a3,j)
a3[j]=0
for(h=k+1,k=r!=null,j=q.length,g=0;h<573;++h){f=l[h]
e=f*2
d=e+1
if(!(d>=0&&d<i))return A.a(a3,d)
c=a3[d]*2+1
if(!(c<i))return A.a(a3,c)
m=a3[c]+1
if(m>o){++g
m=o}a3.$flags&2&&A.c(a3)
a3[d]=m
c=a2.b
c===$&&A.e()
if(f>c)continue
if(!(m<16))return A.a(s,m)
c=s[m]
n&2&&A.c(s)
s[m]=c+1
if(f>=p){c=f-p
if(!(c>=0&&c<j))return A.a(q,c)
b=q[c]}else b=0
if(!(e>=0&&e<i))return A.a(a3,e)
a=a3[e]
e=a4.aN
e===$&&A.e()
a4.aN=e+a*(m+b)
if(k){e=a4.bu
e===$&&A.e()
if(!(d<r.length))return A.a(r,d)
a4.bu=e+a*(r[d]+b)}}if(g===0)return
m=o-1
do{a0=m
for(;;){if(!(a0>=0&&a0<16))return A.a(s,a0)
k=s[a0]
if(!(k===0))break;--a0}n&2&&A.c(s)
s[a0]=k-1
k=a0+1
if(!(k<16))return A.a(s,k)
s[k]=s[k]+2
if(!(o<16))return A.a(s,o)
s[o]=s[o]-1
g-=2}while(g>0)
for(m=o;m!==0;--m){if(!(m>=0))return A.a(s,m)
f=s[m]
while(f!==0){--h
if(!(h>=0&&h<573))return A.a(l,h)
a1=l[h]
n=a2.b
n===$&&A.e()
if(a1>n)continue
n=a1*2
k=n+1
if(!(k>=0&&k<i))return A.a(a3,k)
j=a3[k]
if(j!==m){e=a4.aN
e===$&&A.e()
if(!(n>=0&&n<i))return A.a(a3,n)
a4.aN=e+(m-j)*a3[n]
a3.$flags&2&&A.c(a3)
a3[k]=m}--f}}},
cV(a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this,a0=a.a
a0===$&&A.e()
s=a.c
s===$&&A.e()
r=s.a
q=s.d
a1.to=0
a1.x1=573
for(s=a0.length,p=a1.ry,o=p.$flags|0,n=a1.x2,m=n.$flags|0,l=a0.$flags|0,k=0,j=-1;k<q;++k){i=k*2
if(!(i<s))return A.a(a0,i)
if(a0[i]!==0){i=++a1.to
o&2&&A.c(p)
if(!(i>=0&&i<573))return A.a(p,i)
p[i]=k
m&2&&A.c(n)
if(!(k<573))return A.a(n,k)
n[k]=0
j=k}else{++i
l&2&&A.c(a0)
if(!(i<s))return A.a(a0,i)
a0[i]=0}}for(i=r!=null;h=a1.to,h<2;){++h
a1.to=h
if(j<2){++j
g=j}else g=0
o&2&&A.c(p)
if(!(h>=0))return A.a(p,h)
p[h]=g
h=g*2
l&2&&A.c(a0)
if(!(h>=0&&h<s))return A.a(a0,h)
a0[h]=1
m&2&&A.c(n)
if(!(g>=0))return A.a(n,g)
n[g]=0
f=a1.aN
f===$&&A.e()
a1.aN=f-1
if(i){f=a1.bu
f===$&&A.e();++h
if(!(h<r.length))return A.a(r,h)
a1.bu=f-r[h]}}a.b=j
for(k=B.a.q(h,2);k>=1;--k)a1.df(a0,k)
g=q
do{k=p[1]
i=a1.to--
if(!(i>=0&&i<573))return A.a(p,i)
i=p[i]
o&2&&A.c(p)
p[1]=i
a1.df(a0,1)
e=p[1]
i=--a1.x1
if(!(i>=0&&i<573))return A.a(p,i)
p[i]=k;--i
a1.x1=i
if(!(i>=0))return A.a(p,i)
p[i]=e
i=g*2
h=k*2
if(!(h>=0&&h<s))return A.a(a0,h)
f=a0[h]
d=e*2
if(!(d>=0&&d<s))return A.a(a0,d)
c=a0[d]
l&2&&A.c(a0)
if(!(i<s))return A.a(a0,i)
a0[i]=f+c
if(!(k>=0&&k<573))return A.a(n,k)
c=n[k]
if(!(e>=0&&e<573))return A.a(n,e)
f=n[e]
i=c>f?c:f
m&2&&A.c(n)
if(!(g<573))return A.a(n,g)
n[g]=i+1;++h;++d
if(!(d<s))return A.a(a0,d)
a0[d]=g
if(!(h<s))return A.a(a0,h)
a0[h]=g
b=g+1
p[1]=g
a1.df(a0,1)
if(a1.to>=2){g=b
continue}else break}while(!0)
s=--a1.x1
o=p[1]
if(!(s>=0&&s<573))return A.a(p,s)
p[s]=o
a.hY(a1)
A.r8(a0,j,a1.rx)}}
A.kh.prototype={}
A.fl.prototype={
gaL(){var s=this.a
if(s==null)return s
s.d===$&&A.e()
return s},
eG(){var s,r,q,p=this
p.w=p.r=0
if(p.gaL()==null)return
s=p.c
if(!(s instanceof A.bc)){p.d=s
p.c=A.e7(B.n,32768)}try{for(;;){r=p.gaL()
q=r.c
r=r.d
r===$&&A.e()
if(!(q<r))break
if(!p.ig())return
p.ey(32768)}}finally{p.ey(0)
p.c=s
p.d=null}},
ey(a){var s,r,q,p,o=this.d
if(o==null)return
s=t.bl.a(this.c)
r=s.b-a
if(r<(a===0?1:1048576))return
q=s.b_()
o.aq(A.E(q,0,r))
p=A.e7(B.n,2097152)
p.aq(A.E(q,r,null))
this.c=p},
ig(){var s,r,q,p=this,o=p.gaL()
if(o!=null){s=o.c
r=o.d
r===$&&A.e()
r=s>=r
s=r}else s=!0
if(s)return!1
q=p.av(3)
s=(q&1)===0
switch(B.a.n(q,1)){case 0:if(p.io()===-1)return!1
break
case 1:if(p.ep($.p6(),$.p5())===-1)return!1
break
case 2:if(p.ik()===-1)return!1
break
default:return!1}if(!s)p.f=!0
return s},
av(a){var s,r,q,p,o=this
if(a===0)return 0
while(s=o.w,s<a){s=o.gaL()
r=s.c
s=s.d
s===$&&A.e()
if(r>=s)return-1
s=o.gaL()
r=s.b
r.toString
s=s.c++
if(!(s>=0&&s<r.length))return A.a(r,s)
q=r[s]
s=o.r
r=o.w
o.r=(s|B.a.m(q,r))>>>0
o.w=r+8}r=o.r
p=B.a.B(1,a)
o.r=B.a.bb(r,a)
o.w=s-a
return(r&p-1)>>>0},
dh(a){var s,r,q,p,o,n,m=this,l=a.a
l===$&&A.e()
s=a.b
while(m.w<s){r=m.gaL()
q=r.c
r=r.d
r===$&&A.e()
if(q>=r)break
r=m.gaL()
q=r.b
q.toString
r=r.c++
if(!(r>=0&&r<q.length))return A.a(q,r)
p=q[r]
r=m.r
q=m.w
m.r=(r|B.a.m(p,q))>>>0
m.w=q+8}r=m.r
q=(r&B.a.m(1,s)-1)>>>0
if(!(q<l.length))return A.a(l,q)
o=l[q]
n=o>>>16
if(n===0||n>m.w)return-1
m.r=B.a.bb(r,n)
m.w-=n
return o&65535},
io(){var s,r,q=this
q.w=q.r=0
s=q.av(16)
if(s!==(q.av(16)^65535)>>>0)return-1
if(s>q.gaL().gj(0))return-1
r=q.gaL().dR(s)
q.c.bS(r)
return 0},
ik(){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=g.av(5)
if(f===-1)return-1
f+=257
if(f>286)return-1
s=g.av(5)
if(s===-1)return-1;++s
if(s>32)return-1
r=g.av(4)
if(r===-1)return-1
r+=4
if(r>19)return-1
q=new Uint8Array(19)
for(p=0;p<r;++p){o=g.av(3)
if(o===-1)return-1
n=B.ax[p]
if(!(n<19))return A.a(q,n)
q[n]=o}m=g.f9(q,!0)
if(m==null)return-1
n=f+s
l=new Uint8Array(n)
k=J.ck(B.d.gR(l),0,f)
j=J.ck(B.d.gR(l),f,s)
if(g.i5(n,m,l)===-1)return-1
i=g.f8(k)
n=i==null
h=n?null:g.f8(j)
if(n||h==null)return-1
return g.ep(i,h)},
f9(a,b){var s,r
t.L.a(a)
try{s=A.lL(a,b)
return s}catch(r){if(A.a3(r) instanceof A.h)throw r
else throw r}},
f8(a){return this.f9(a,!1)},
ep(a,b){var s,r,q,p,o,n,m,l,k,j=this
for(;;){s=j.dh(a)
if(s<0||s>285)return-1
if(s===256)break
if(s<256){j.c.K(s&255)
continue}r=s-257
if(!(r>=0&&r<31))return A.a(B.az,r)
q=j.av(B.az[r])
if(q<0)return-1
if(!(r<29))return A.a(B.ay,r)
p=B.ay[r]
o=j.dh(b)
if(o<0||o>29)return-1
if(!(o>=0&&o<30))return A.a(B.W,o)
n=j.av(B.W[o])
if(n<0)return-1
m=B.en[o]+n
if(m>=1){l=j.c
l=m>l.gj(l)}else l=!0
if(l)return-1
j.c.bR(m,p+q)}while(p=j.w,p>=8){j.w=p-8
p=j.gaL()
l=p.c
if(1>=l)p.c=0
else{k=p.d
k===$&&A.e()
if(1<=l-k)p.c=k
else p.c=l-1}}return 0},
i5(a,b,c){var s,r,q,p,o,n,m,l,k=this
for(s=0,r=0;r<a;){q=k.dh(b)
if(q===-1)return-1
p=0
switch(q){case 16:if(r===0)return-1
o=k.av(2)
if(o===-1)return-1
o+=3
if(r+o>a)return-1
for(n=c.$flags|0;m=o-1,o>0;o=m,r=l){l=r+1
n&2&&A.c(c)
if(!(r>=0&&r<c.length))return A.a(c,r)
c[r]=s}break
case 17:o=k.av(3)
if(o===-1)return-1
o+=3
if(r+o>a)return-1
for(n=c.$flags|0;m=o-1,o>0;o=m,r=l){l=r+1
n&2&&A.c(c)
if(!(r>=0&&r<c.length))return A.a(c,r)
c[r]=0}s=p
break
case 18:o=k.av(7)
if(o===-1)return-1
o+=11
if(r+o>a)return-1
for(n=c.$flags|0;m=o-1,o>0;o=m,r=l){l=r+1
n&2&&A.c(c)
if(!(r>=0&&r<c.length))return A.a(c,r)
c[r]=0}s=p
break
default:if(q<0||q>15)return-1
l=r+1
c.$flags&2&&A.c(c)
if(!(r>=0&&r<c.length))return A.a(c,r)
c[r]=q
r=l
s=q
break}}return 0}}
A.iJ.prototype={
dE(a,b,c){var s,r=null
t.L.a(a)
s=A.e7(B.n,b<32768?b:r)
this.j8(A.dQ(a,B.n,r,r),s,b,!1,r,!0)
return s.b_()},
j8(a,b,c,d,e,f){return A.oL(b,c,new A.iL(a,!0,!1,e))}}
A.iL.prototype={
$1(a){var s=this
return B.b6.j7(s.a,a,s.c,s.d,s.b)},
$S:16}
A.eg.prototype={
gfv(){var s=this
return!s.r&&s.c===s.e&&s.b===s.w},
cI(a,b,c){var s,r,q,p,o,n,m,l,k=this
if(c<=0||b<0||b+c>a.length)return!1
s=b+c
r=s-1
q=a.length
if(!(r>=0&&r<q))return A.a(a,r)
p=a[r]
if(p===0)return!1
r=A.k(a,0,null)
k.d=r
k.e=b
k.f=s
k.r=!1
if(c>=4){s-=4
k.c=s
k.a=r.getUint32(s,!0)
k.w=32}else{k.c=b
for(o=c-1,n=0;o>=0;--o){s=b+o
if(!(s>=0&&s<q))return A.a(a,s)
n=(n<<8|a[s])>>>0}k.a=B.a.B(n,4-c<<3>>>0)
k.w=c<<3>>>0}if(p>=16){m=p>>>4
l=4}else{m=p
l=0}if(m>=4){m=m>>>2
l+=2}k.b=8-(m>=2?l+1:l)
return!0},
jC(a){return B.a.aj(B.a.m(this.a,this.b),32-a)},
cz(a){var s
if(a===0)return 0
s=this.jC(a)
this.b+=a
return s},
dT(){var s,r,q=this,p=q.b,o=q.w
if(p>o){q.r=!0
q.b=o
return}o=q.c
s=q.e
if(o===s)return
r=o-B.a.n(p,3)
if(r<s){q.b=p-(o-s<<3>>>0)
q.c=s
p=s}else{q.c=r
q.b=p&7
p=r}q.a=q.d.getUint32(p,!0)}}
A.fZ.prototype={
dw(a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2=this,a3=B.a.B(1,a9),a4=$.n2()
if(!(a6<3))return A.a(a4,a6)
s=a4[a6]
r=$.n3()[a6]
q=$.mZ()
a4=a2.e
p=a2.f
A.mI(a7,a8,a3,a4,p)
for(o=p.$flags|0,n=a2.x,m=n.$flags|0,l=a2.y,k=l.$flags|0,j=a2.z,i=r.length,h=j.$flags|0,g=a2.Q,f=s.length,e=g.$flags|0,d=0;d<a3;++d){if(!(d<512))return A.a(a4,d)
c=a4[d]
if(!(c<53))return A.a(p,c)
b=p[c]
o&2&&A.c(p)
p[c]=b+1
if(!(b>=0&&b<2048))return A.a(q,b)
a=a9-q[b]
a0=a5+d
a1=B.a.m(b,a)
m&2&&A.c(n)
if(!(a0<1440))return A.a(n,a0)
n[a0]=a5+a1-a3
k&2&&A.c(l)
l[a0]=a
if(!(c<i))return A.a(r,c)
a1=r[c]
h&2&&A.c(j)
j[a0]=a1
if(!(c<f))return A.a(s,c)
a1=s[c]
e&2&&A.c(g)
g[a0]=a1}},
aR(){var s=this,r=s.at,q=B.a.n(r,3),p=s.as,o=p-q,n=s.ay
if(o<n){s.at=r-(p-n<<3>>>0)
s.as=n
r=n}else{s.as=o
s.at=r&7
r=o}s.ax=s.ch.getUint32(r,!0)},
az(a){var s,r,q
if(a===0)return 0
s=this.ax
r=this.at
q=B.a.aj(B.a.m(s,r),32-a)
this.at=r+a
return q},
iM(a){var s,r=this
if(a<=24)return r.az(a)
s=r.az(a-24)
r.aR()
return s*16777216+r.az(24)},
fL(b6,b7,b8,b9,c0,c1,c2,c3,c4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3=this,a4="Sequences ran past the block",a5=a3.x,a6=a3.y,a7=a3.z,a8=a3.Q,a9=A.k(c1.c,0,null),b0=c1.r,b1=c0.c,b2=c1.e+c4,b3=b2+64,b4=b8+b9,b5=b4-1
if(!(b5>=0&&b5<b6.length))return A.a(b6,b5)
s=b6[b5]
if(s===0)throw A.b(A.aw("Bitstream ends in a zero byte"))
if(b9>=4){a3.ay=b8
r=32}else{a3.ay=b4-4
r=b9<<3>>>0}a3.ch=b7
b4-=4
a3.as=b4
a3.ax=b7.getUint32(b4,!0)
a3.at=8-(B.a.gC(s)-1)
b4=a3.a
b5=a3.b
q=b4[0]+a3.az(b5[0])
a3.aR()
p=b4[1]+a3.az(b5[1])
a3.aR()
o=b4[2]+a3.az(b5[2])
n=c2[0]
m=c2[1]
l=c2[2]
k=c1.e
for(b4=a9.$flags|0,b5=b0!==0,j=c3,i=b3;j>0;--j){a3.aR()
if(!(p>=0&&p<1440))return A.a(a8,p)
h=a8[p]+a3.iM(a7[p])
a3.aR()
if(!(o>=0&&o<1440))return A.a(a8,o)
g=a8[o]+a3.az(a7[o])
a3.aR()
if(!(q>=0&&q<1440))return A.a(a8,q)
f=a8[q]+a3.az(a7[q])
if(j!==1){a3.aR()
q=a5[q]+a3.az(a6[q])
a3.aR()
o=a5[o]+a3.az(a6[o])
a3.aR()
p=a5[p]+a3.az(a6[p])}if(h>3){e=h-3
l=m
m=n
n=e}else{d=f===0?h+1:h
if(d===1)e=n
else{if(d===2){e=m
c=e}else{if(d===3){e=l
c=e}else{e=n-1
if(e===0)throw A.b(A.aw("Repeat offset underflows"))
c=e}l=m}m=n
n=c}}b=k+f
a=b+g
if(a>b2)throw A.b(A.aw(a4))
A.nR(a9,k,i,f)
i+=f
a0=b-e
if(a0<0){a0+=b0
if(!b5||a0<=b)throw A.b(A.aw("Match offset "+e+" reaches before the start of the output"))
k=A.qS(c1.c,b,a0,g,b0)
continue}if(e>=8){A.nR(a9,b,a0,g)
k=a}else for(k=b;k<a;a0=a1,k=b){b=k+1
a1=a0+1
a2=a9.getUint8(a0)
b4&2&&A.c(a9,9)
a9.setUint8(k,a2)}}if(k>b2||i>b3+b1)throw A.b(A.aw(a4))
if(a3.as!==a3.ay||a3.at!==r)throw A.b(A.aw("Sequence bitstream was not fully consumed"))
b4=k+(b3+b1-i)
if(b4>b2)throw A.b(A.aw("Block output is larger than a block"))
b5=c1.c
B.d.F(b5,k,b4,b5,i)
c2.$flags&2&&A.c(c2)
if(0>=3)return A.a(c2,0)
c2[0]=n
if(1>=3)return A.a(c2,1)
c2[1]=m
if(2>=3)return A.a(c2,2)
c2[2]=l
return b4}}
A.eh.prototype={
N(a,b,c){this.du(c>=32?b:(b&B.a.m(1,c)-1)>>>0,c)
return},
du(a,b){var s=this,r=s.d&63
if(r>=32)s.c=(s.c|A.mK(a,r-32))>>>0
else{s.b=(s.b|A.mK(a,r))>>>0
if(r>0)s.c=(s.c|B.a.aj(a,32-r))>>>0}s.d+=b
return},
S(){var s,r=this,q=B.a.n(r.d,3),p=r.a,o=r.e,n=r.b
p.$flags&2&&A.c(p,11)
p.setUint32(o,n,!0)
p.setUint32(r.e+4,r.c,!0)
r.e+=q
r.d&=7
s=q<<3&63
if(s>=32){r.b=B.a.aj(r.c,s-32)
r.c=0}else if(s>0){r.b=(B.a.bo(r.b,s)|A.mK(r.c,32-s))>>>0
r.c=B.a.bo(r.c,s)}return},
a1(){var s,r=this
r.du(1,1)
r.S()
s=r.e
return s+(r.d>0?1:0)}}
A.iS.prototype={
l(a){return"ZstdBlockException: "+this.a}}
A.iQ.prototype={
dD(a,b,c,d,e,f){var s,r,q,p,o,n,m,l=b+3
if(l>c)A.rH()
s=a.length
if(!(b>=0&&b<s))return A.a(a,b)
r=a[b]
q=b+1
if(!(q<s))return A.a(a,q)
q=a[q]
p=b+2
if(!(p<s))return A.a(a,p)
o=r|q<<8|a[p]<<16
this.c=(o&1)!==0
n=o>>>3
if(n>f)A.rJ(n)
switch(o>>>1&3){case 0:if(l+n>c)A.tL()
d.aY(n)
m=d.e
s=m+n
B.d.F(d.c,m,s,a,l)
d.e=s
return 3+n
case 1:if(l>=c)A.tZ()
d.aY(n)
m=d.e
r=d.c
q=m+n
if(!(l>=0&&l<s))return A.a(a,l)
B.d.O(r,m,q,a[l])
d.e=q
return 4
case 2:s=l+n
if(s>c)A.rR()
d.aY(f*2+128)
r=this.a
this.b.j4(a,l+r.dD(a,l,s,f,d.c,d.e+f+64),s,r,d,e,f)
return 3+n
default:A.tY()}}}
A.iR.prototype={
jG(a,b,c,d){var s,r,q,p=this,o=null,n=p.b
n.p4=c
n.jF(a,b,c)
s=p.r
if(s!=null)s.jn(a,b,c)
s=p.d
s.dM(d)
if(d.e){r=p.a
r.jw(d.r,d.f.b)
q=n.k4
q.cx=r.e?r.a:o
n=s.x
q.cy=n.e?n.a:o
n=s.y
q.db=n.e?n.a:o
n=s.z
q.dx=n.e?n.a:o}},
fs(a2,a3,a4,a5,a6,a7,a8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=this,a1=a0.at
a0.at=!1
if(!a1)a0.d.y.e=!1
s=a4-a3
r=s>0
if(r){q=a8[0]
p=a8[1]
o=a8[2]
n=a0.r
m=a0.w
l=a0.ax
if(n!=null&&m!=null){n.fV(a2,A.k(a2,0,null),a3,a4,m)
a0.b.p1=m}else if(l!=null)a0.b.p1=l
k=a0.b
j=a0.c
j.r=j.e=0
k.rx=!1
i=k.p2
if(i<a5)i=k.p2=a5
if(a3>i+384){h=a3-i-384
k.p2=a3-(h<192?h:192)}g=A.k(a2,0,null)
i=k.p4
f=i>a5
k.RG=f
e=k.a
d=e.a
if(d===5){if(e.r>=3&&k.k4.f===0&&!f&&a3===i){i=k.fx
f=a8[0]
i.$flags&2&&A.c(i)
i[0]=f
i[1]=a8[1]
i[2]=a8[2]
k.eP(a2,g,a3,a4,a5,j,i)
j.r=j.e=0
k.ag()}k.eP(a2,g,a3,a4,a5,j,a8)}else if(d===0)if(k.eV(a4,a5))k.im(a2,g,a3,a4,a5,j,a8)
else k.il(a2,g,a3,a4,a5,j,a8)
else if(d===1)if(k.eV(a4,a5))k.ij(a2,g,a3,a4,a5,j,a8)
else k.ii(a2,g,a3,a4,a5,j,a8)
else k.ih(a2,g,a3,a4,a5,j,a8,d===4)
if(l!=null)l.h0(s)
if(a0.x){c=a0.e.ja(a0.f,j,a0.a,a0.d)
if(c>0){a0.iS(a2,a3,s,a6,a7,a8,a1,c,q,p,o)
return}}b=j.e
a=a0.ei(a2,a3,s,0,j.r,0,b,a1)
if(a===1){a8.$flags&2&&A.c(a8)
a8[0]=q
a8[1]=p
a8[2]=o
A.ei(a6,a7,1,s)
if(!(a3>=0&&a3<a2.length))return A.a(a2,a3)
a6.K(a2[a3])
return}if(a>0){A.ei(a6,a7,2,a)
a6.aq(A.E(a0.f,0,a))
a0.d.aA()
a0.a.aA()
return}a8.$flags&2&&A.c(a8)
a8[0]=q
a8[1]=p
a8[2]=o}A.ei(a6,a7,0,s)
if(r)a6.aq(A.E(a2,a3,a4))},
iS(a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3=this,a4=a3.y
a4.$flags&2&&A.c(a4)
a4[0]=b3
a4[1]=b4
a4[2]=b5
s=a3.z
B.j.aI(s,0,a4)
for(r=a3.Q,q=a3.c,p=a3.e.a,o=a5.length,n=a3.f,m=a3.d,l=m.x,k=m.y,m=m.z,j=a3.a,i=a6,h=0,g=0,f=0;f<=b2;++f,g=e){if(!(f<198))return A.a(p,f)
e=p[f]
d=q.cs(0,g)
c=q.cs(g,e)
b=e===q.r?q.e:d+c
a=c+q.jz(g,e)
h+=a
a0=f===b2
if(a0)a+=a7-h
B.j.aI(r,0,a4)
A.vs(a4,s,q,g,e)
a1=a3.ei(a5,i,a,g,e,d,b,b1)
a2=a0&&a9
if(a1>1){A.ei(a8,a2,2,a1)
a8.aq(A.E(n,0,a1))
l.aA()
k.aA()
m.aA()
j.aA()}else{if(a1===1){A.ei(a8,a2,1,a)
if(!(i>=0&&i<o))return A.a(a5,i)
a8.K(a5[i])}else{A.ei(a8,a2,0,a)
a8.aq(A.E(a5,i,i+a))}B.j.aI(a4,0,r)}i+=a}s=a4[0]
b0.$flags&2&&A.c(b0)
if(0>=3)return A.a(b0,0)
b0[0]=s
s=a4[1]
if(1>=3)return A.a(b0,1)
b0[1]=s
a4=a4[2]
if(2>=3)return A.a(b0,2)
b0[2]=a4},
ei(a,b,c,d,e,f,g,h){var s=this,r=e-d,q=r===0||B.a.V(g-f,r)>=20,p=s.f,o=s.c,n=s.a.jf(p,0,o.a,f,g,q),m=n+s.d.je(p,n,o,d,e)
if(m>=c-(B.a.n(c,s.as)+2))m=0
if(!h&&m<25&&c>1&&A.qE(a,b,b+c))return 1
return m}}
A.iT.prototype={
h_(a,b,c,d,e,f){var s,r,q=c<d?c:d
if(q<131072||f<3)return q
s=e.a
if(!(s<6))return A.a(B.as,s)
r=B.as[s]
if(s===3&&e.r>1)r=3
return r===0?this.hX(a,b,q):this.hs(a,b,q,r-1)},
hX(a,b,c){var s,r,q,p,o,n,m=this,l=m.a
m.bD(a,b,512,l,1,8)
m.d=512
s=m.b
m.bD(a,b+c-512,512,s,1,8)
m.e=512
if(!m.eu(0,8))return c
r=B.a.n(c,1)
q=m.c
m.bD(a,b+r-256,512,q,1,8)
p=m.cW(l,m.d,q,512,8)
o=m.cW(s,m.e,q,512,8)
n=p-o
if((n<0?-n:n)<87381)return r
return p>o?B.a.n(c,2):c-B.a.n(c,2)},
hs(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this
if(!(d>=0&&d<4))return A.a(B.aq,d)
s=B.aq[d]
r=B.dM[d]
q=f.a
f.bD(a,b,8191,q,s,r)
p=B.a.V(8191,s)
f.d=p
for(o=c-8192,n=f.b,m=q.$flags|0,l=3,k=8192;k<=o;k+=8192){f.bD(a,b+k,8191,n,s,r)
f.e=p
if(f.eu(l,r))return k
for(j=B.a.B(1,r),i=0;i<j;++i){if(!(i<1024))return A.a(q,i)
h=q[i]
g=n[i]
m&2&&A.c(q)
q[i]=h+g}f.d=f.d+f.e
if(l>0)--l}return c},
bD(a,b,c,d,e,f){var s,r,q,p,o,n
B.j.O(d,0,B.a.B(1,f),0)
if(f===8){for(s=a.length,r=d.$flags|0,q=0;q<c;q+=e){p=b+q
if(!(p>=0&&p<s))return A.a(a,p)
p=a[p]
if(!(p<1024))return A.a(d,p)
o=d[p]
r&2&&A.c(d)
if(!(p<1024))return A.a(d,p)
d[p]=o+1}return}n=32-f
for(s=a.length,r=d.$flags|0,q=0;q<c;q+=e){p=b+q
if(!(p>=0&&p<s))return A.a(a,p)
o=a[p];++p
if(!(p<s))return A.a(a,p)
p=B.a.aj(((o|a[p]<<8)>>>0)*2654435769>>>0,n)
if(!(p<1024))return A.a(d,p)
o=d[p]
r&2&&A.c(d)
if(!(p<1024))return A.a(d,p)
d[p]=o+1}},
eu(a,b){var s=this
return s.cW(s.a,s.d,s.b,s.e,b)>=B.a.q(s.d*s.e*(14+a),16)},
cW(a,b,c,d,e){var s,r,q,p
for(s=B.a.B(1,e),r=0,q=0;q<s;++q){if(!(q<1024))return A.a(a,q)
p=a[q]*d-c[q]*b
r+=p<0?-p:p}return r}}
A.m1.prototype={}
A.j0.prototype={
l(a){return"ZstdFrameException: "+this.a}}
A.j1.prototype={}
A.iZ.prototype={
j5(a1,a2,a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this,a=b.a,a0=a.a
a0.w=!1
a0.c=0
s=a.b
r=s.c
r.$flags&2&&A.c(r)
r[0]=0
r[1]=0
r[2]=0
a.c=!1
r=a7==null
if(!r&&a7.e){q=a0.d
p=a7.f
B.D.aI(q.a,0,p.a)
q.b=p.b
a0.w=!0
s.dM(a7)}a0=b.b
s=r?null:a7.d
B.j.aI(a0,0,s==null?$.n_():s)
o=a5.e
if(o)b.c.ag()
n=a5.b
s=n<131072
m=s?n:131072
l=(s?n:131072)*2+128
a4.x=l
k=a4.gj(0)
for(j=a5.c,s=b.c,i=a4.b,r=j!=null,q=i!=null,h=a2;;){a4.aY(l)
g=a4.e
h+=a.dD(a1,h,a3,a4,a0,m)
if(o)s.ap(a4.c,g,a4.e-g)
p=a4.f
f=a4.e
e=a4.w
d=p+f-e-k
if(r&&d>j){a4.e=g
if(r&&d!==j)A.d(A.aG("Frame produced "+d+" bytes against the "+A.G(j)+" it declared"))
p=g}else p=f
if(a4.z){g=a4.y
g=g>e?g:e
if(q&&p>g)a4.d5(i,g,p)
a4.y=a4.e}if(a.c)break}A.qI(a4.gj(0)-k,a5)
if(o){c=h+4
if(c>a3)throw A.b(A.aG("Content checksum is truncated"))
a=a1.length
if(!(h>=0&&h<a))return A.a(a1,h)
a0=a1[h]
r=h+1
if(!(r<a))return A.a(a1,r)
r=a1[r]
q=h+2
if(!(q<a))return A.a(a1,q)
q=a1[q]
p=h+3
if(!(p<a))return A.a(a1,p)
p=a1[p]
a=s.bl().b
if(a!==(a0|r<<8|q<<16|p<<24)>>>0)A.d(A.lG("Content checksum does not match"))
h=c}return h-a2}}
A.j_.prototype={
jk(a,b,c,d,e,f){var s=a.jS(b)
if(s!=null){this.ff(null,s,0,b,c,!0,e,f)
return}this.ff(a,null,0,b,c,!0,e,f)},
ff(c5,c6,c7,c8,c9,d0,d1,d2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0=null,c1=d1==null,c2=!c1&&d1.c>=8&&!B.d.gT(d1.b)?d1:c0,c3=c2==null,c4=c3?c0:c2.b.length
if(c4==null)c4=0
c1=c1?c0:d1.c
s=A.vr(d2,c8+(c1==null?0:c1))
c1=s.b
r=B.a.B(1,c1)
q=c8<=r
p=q?c8:r
o=c9.b
n=c3?c0:c2.a
A.qJ(c9,c8,q,!0,c1,n==null?0:n)
c1=this.a
c1.ag()
if(c6!=null)c1.ap(c6,c7,c8)
m=p<131072?p:131072
l=A.qD(m,s)
n=l.b
k=n.gh2()
j=n.b
i=n.c
h=n.cx
g=n.ch
f=j.length+i.length+h.length+g.length
if(f<r)f=r
e=c6==null
d=!e
if(!d||!c3){c=e&&r+f+m+k<c8?r+f+m+k:c8
b=new Uint8Array(c4+c)
if(!c3)B.d.H(b,0,c4,c2.b)
if(d)B.d.F(b,c4,c4+c8,c6,c7)
a=c4
a0=b}else{a=c7
a0=c6}a1=a-c4
d=this.b
a2=c3?c0:c2.d
B.j.aI(d,0,a2==null?$.n_():a2)
if(!c3)l.jG(a0,a1,a,c2)
if(c8===0)l.fs(a0,a,a,a1,c9,!0,d)
a3=e?a:a+c8
a4=e?0:c8
for(c3=this.c,e=a0.length,a2=l.r,a5=0,a6=0;a6<c8;a=b6){if(a3-a<m&&a4<c8){if(a3===e){a7=a>r?a-r:0
a7-=B.a.A(a7,k)
a3-=a7
B.d.F(a0,0,a3,a0,a7)
a-=a7
a1=a1>a7?a1-a7:0
if(n.a.a>=4){A.nN(j,a7)
A.nN(i,a7)}else{A.jj(j,a7)
A.jj(i,a7)}A.jj(h,a7)
A.jj(g,a7)
a8=n.p2
n.p2=a8>a7?a8-a7:0
a8=n.CW
n.CW=a8>a7?a8-a7:0
a8=n.p4
n.p4=a8>a7?a8-a7:0
a8=n.R8
n.R8=a8>a7?a8-a7:0
if(a2!=null)a2.h1(a7)}a9=e-a3
b0=c8-a4
if(a9>b0)a9=b0
for(b1=0;b1<a9;){b2=c5.jJ(a0,a3+b1,a9-b1)
if(b2<=0)throw A.b(A.i5("zstd: the input ended "+a9+" bytes early"))
b1+=b2}c1.ap(a0,a3,a9)
a3+=a9
a4+=a9}b3=c3.h_(a0,a,c8-a6,m,s,a5)
a8=n.R8
b4=(a8!==0&&a+b3-a8>r?n.R8=0:a8)!==0?a1:a-r
b5=c9.b
b6=a+b3
a8=b4>a1?b4:a1
a6+=b3
l.fs(a0,a,b6,a8,c9,a6===c8,d)
a8=c9.b
a5+=b3-(a8-b5)
if(a6===b3&&a6<c8){b7=c8+B.a.n(c8,7)+64
b8=a8-o
a9=b8+B.a.V(b8*(c8-a6),a6)
a9+=B.a.n(a9,3)
c9.aY(o+(a9<b7?a9:b7))}}b9=c1.bl().b
c9.K(b9&255)
c9.K(b9>>>8&255)
c9.K(b9>>>16&255)
c9.K(b9>>>24&255)}}
A.j6.prototype={}
A.j3.prototype={}
A.j5.prototype={
l(a){return"ZstdFseException: "+this.a}}
A.j4.prototype={
l(a){return"ZstdFseEncoderException: "+this.a}}
A.j2.prototype={
bs(a1,a2,a3,a4,a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this,a0=B.a.m(1,a3)
a.c=a3
a.d=a2
a6.$flags&2&&A.c(a6)
s=a6.length
if(0>=s)return A.a(a6,0)
a6[0]=0
for(r=a2+1,q=a6.$flags|0,p=a1.length,o=1;o<=r;++o){n=o-1
if(!(n<p))return A.a(a1,n)
m=a1[n]
if(!(n<s))return A.a(a6,n)
n=a6[n]
l=m===-1?1:m
q&2&&A.c(a6)
if(!(o<s))return A.a(a6,o)
a6[o]=n+l}A.mI(a1,a2,a0,a4,a5)
for(r=a4.length,q=a.a,n=a6.$flags|0,l=q.$flags|0,k=0;k<a0;++k){if(!(k<r))return A.a(a4,k)
j=a4[k]
if(!(j<s))return A.a(a6,j)
i=a6[j]
n&2&&A.c(a6)
a6[j]=i+1
l&2&&A.c(q)
if(!(i>=0&&i<q.length))return A.a(q,i)
q[i]=a0+k}for(h=a.b,s=h.$flags|0,g=(a3<<16>>>0)-a0,f=(a3+1<<16>>>0)-a0,e=0,o=0;o<=a2;++o){if(!(o<p))return A.a(a1,o)
m=a1[o]
if(m===0){d=f
c=0}else if(m===-1||m===1){c=e-1;++e
d=g}else{b=a3-(B.a.gC(m-1)-1)
d=(b<<16>>>0)-B.a.m(m,b)
c=e-m
e+=m}r=o*2
s&2&&A.c(h)
q=h.length
if(!(r<q))return A.a(h,r)
h[r]=d;++r
if(!(r<q))return A.a(h,r)
h[r]=c}},
bd(a){var s,r,q,p,o=this.b,n=a*2,m=o.length
if(!(n>=0&&n<m))return A.a(o,n)
s=o[n]
r=B.a.n(s+32768,16)
q=this.a
p=B.a.n((r<<16>>>0)-s,r);++n
if(!(n<m))return A.a(o,n)
n=p+o[n]
if(!(n>=0&&n<q.length))return A.a(q,n)
return q[n]},
aM(a,b,c){var s,r,q,p=this.b,o=c*2,n=p.length
if(!(o>=0&&o<n))return A.a(p,o)
s=B.a.n(b+p[o],16)&63
a.N(0,b,s)
r=this.a
q=B.a.bb(b,s);++o
if(!(o<n))return A.a(p,o)
o=q+p[o]
if(!(o>=0&&o<r.length))return A.a(r,o)
return r[o]}}
A.jb.prototype={}
A.j9.prototype={
l(a){return"ZstdHuffmanException: "+this.a}}
A.ja.prototype={}
A.j8.prototype={
l(a){return"ZstdHuffmanEncoderException: "+this.a}}
A.j7.prototype={
fn(a,b){var s,r,q,p,o,n,m,l,k=this
k.r=0
for(s=0,r=0;r<256;++r)if(a[r]!==0){++s
k.r=r}if(s<2)return!1
if(k.c)q=k.iE(a,s)
else{p=B.a.gC(b-1)-1-1
q=p>=0&&p<11?p:11
o=B.a.gC(b)-1+1
n=B.a.gC(k.r)-1+2
m=o<n?o:n
if(m>q)q=m
if(q<5)q=5}k.f6(a)
l=s-1
k.f=k.eL(l,q,k.ef(l))
k.eb(l)
return!0},
iE(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=B.a.gC(b)-1+1
for(s=g.b,r=b-1,q=g.d,p=f,o=4611686018427388e3,n=11;p<=11;++p){g.f6(a)
m=g.eL(r,p,g.ef(r))
if(m<p&&p>f)break
g.f=m
g.eb(r)
l=g.dY(q,0)
if(l<0)continue
for(k=g.r,j=0,i=0;i<=k;++i){if(!(i<256))return A.a(s,i)
j+=s[i]*a[i]}h=B.a.n(j,3)+l
if(h>o+1)break
if(h<o){n=p
o=h}}return n},
f6(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=f.Q
B.j.O(e,0,192,0)
for(s=0;s<=f.r;++s){if(!(s<256))return A.a(a,s)
r=a[s]
if(r!==0){q=r<165?r:A.ds(r)+158
if(!(q>=0&&q<192))return A.a(e,q)
p=e[q]
e.$flags&2&&A.c(e)
e[q]=p+1}}for(q=e.$flags|0,p=f.as,o=p.$flags|0,n=191;n>0;n=l){m=e[n]
l=n-1
k=e[l]
q&2&&A.c(e)
e[l]=k+m
o&2&&A.c(p)
p[n]=m}for(q=f.w,k=q.$flags|0,j=f.z,i=j.$flags|0,s=0;s<=f.r;++s){if(!(s<256))return A.a(a,s)
r=a[s]
if(r!==0){h=(r<165?r:A.ds(r)+158)+1
if(!(h>=0&&h<192))return A.a(p,h)
g=p[h]
o&2&&A.c(p)
p[h]=g+1
k&2&&A.c(q)
if(!(g<514))return A.a(q,g)
q[g]=r
i&2&&A.c(j)
j[g]=s}}for(n=165;n<191;++n){q=p[n]
o=e[n]
if(q-o>1)f.dg(o,q-1)}},
dg(a,b){var s,r,q,p,o,n=this
if(b-a<8){n.i9(a,b)
return}for(s=b,r=a;r<s;){q=n.ip(r,s)
p=q-1
o=q+1
if(q-r<s-q){n.dg(r,p)
r=o}else{n.dg(o,s)
s=p}}},
i9(a,b){var s,r,q,p,o,n,m,l,k,j
for(s=a+1,r=this.w,q=r.$flags|0,p=this.z,o=p.$flags|0;s<=b;++s){if(!(s>=0&&s<514))return A.a(r,s)
n=r[s]
m=p[s]
l=s
for(;;){if(l>a){k=l-1
if(!(k>=0))return A.a(r,k)
k=r[k]<n}else k=!1
if(!k)break
j=l-1
if(!(j>=0))return A.a(r,j)
k=r[j]
q&2&&A.c(r)
if(!(l>=0))return A.a(r,l)
r[l]=k
k=p[j]
o&2&&A.c(p)
p[l]=k
l=j}q&2&&A.c(r)
if(!(l>=0))return A.a(r,l)
r[l]=n
o&2&&A.c(p)
p[l]=m}},
ip(a,b){var s,r,q,p=this.w
if(!(b>=0&&b<514))return A.a(p,b)
s=p[b]
r=a-1
for(q=a;q<b;++q){if(!(q>=0))return A.a(p,q)
if(p[q]>s){++r
this.f7(r,q)}}p=r+1
this.f7(p,b)
return p},
f7(a,b){var s,r,q,p,o=this.w
if(!(a>=0&&a<514))return A.a(o,a)
s=o[a]
r=this.z
q=r[a]
if(!(b>=0&&b<514))return A.a(o,b)
p=o[b]
o.$flags&2&&A.c(o)
o[a]=p
p=r[b]
r.$flags&2&&A.c(r)
r[a]=p
o[b]=s
r[b]=q},
ef(a){var s,r,q,p,o,n,m,l,k,j=257+a-1,i=this.w
if(!(a>=0&&a<514))return A.a(i,a)
s=i[a]
r=a-1
if(!(r>=0))return A.a(i,r)
q=i[r]
i.$flags&2&&A.c(i)
i[257]=s+q
q=this.x
q.$flags&2&&A.c(q)
q[a]=257
q[r]=257
p=a-2
for(o=258;o<=j;++o){if(!(o<514))return A.a(i,o)
i[o]=1073741824}for(n=258,m=257;n<=j;){if(p>=0){s=i[p]
if(!(m<514))return A.a(i,m)
s=s<i[m]}else s=!1
l=s?p:m
if(l===p)--p
else ++m
if(p>=0){s=i[p]
if(!(m<514))return A.a(i,m)
s=s<i[m]}else s=!1
k=s?p:m
if(k===p)--p
else ++m
if(!(l>=0&&l<514))return A.a(i,l)
s=i[l]
if(!(k>=0&&k<514))return A.a(i,k)
r=i[k]
if(!(n<514))return A.a(i,n)
i[n]=s+r
q[l]=n
q[k]=n;++n}i=this.y
i.$flags&2&&A.c(i)
if(!(j>=0&&j<514))return A.a(i,j)
i[j]=0
for(o=j-1;o>=257;--o){s=q[o]
if(!(s<514))return A.a(i,s)
i[o]=i[s]+1}for(o=0;o<=a;++o){s=q[o]
if(!(s<514))return A.a(i,s)
i[o]=i[s]+1}return j},
eL(a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=this.y
if(!(a0>=0&&a0<514))return A.a(a,a0)
s=a[a0]
if(s<=a1)return s
r=s-a1
q=B.a.m(1,r)
p=a.$flags|0
o=a0
n=0
for(;;){if(!(o>=0))return A.a(a,o)
m=a[o]
if(!(m>a1))break
n+=q-B.a.m(1,s-m)
p&2&&A.c(a)
a[o]=a1;--o}for(;;){if(!(o>=0&&a[o]===a1))break;--o}n=B.a.ar(n,r)
for(r=this.at,m=r.$flags|0,l=0;l<14;++l){m&2&&A.c(r)
r[l]=4294967295}for(k=o,j=a1;k>=0;--k){i=a[k]
if(i>=j)continue
h=a1-i
m&2&&A.c(r)
if(!(h>=0&&h<14))return A.a(r,h)
r[h]=k
j=i}for(h=this.w;n>0;){g=B.a.gC(n)-1+1
for(;g>1;g=e){if(!(g<14))return A.a(r,g)
f=r[g]
e=g-1
d=r[e]
if(f===4294967295)continue
if(d===4294967295)break
if(!(f>=0&&f<514))return A.a(h,f)
c=h[f]
if(!(d>=0&&d<514))return A.a(h,d)
if(c<=2*h[d])break}for(;;){if(g<14){if(!(g>=0))return A.a(r,g)
c=r[g]===4294967295}else c=!1
if(!c)break;++g}if(g>=14)throw A.b(new A.j8("No rank left to widen",null,null))
c=g-1
n-=B.a.m(1,c)
if(!(g>=0))return A.a(r,g)
k=r[g]
if(!(k>=0&&k<514))return A.a(a,k)
b=a[k]
p&2&&A.c(a)
a[k]=b+1
if(!(c>=0))return A.a(r,c)
if(r[c]===4294967295){m&2&&A.c(r)
r[c]=k}if(k===0){m&2&&A.c(r)
r[g]=4294967295}else{c=k-1
m&2&&A.c(r)
r[g]=c
if(!(c>=0))return A.a(a,c)
if(a[c]!==a1-g)r[g]=4294967295}}while(n<0){h=r[1]
if(h===4294967295){for(;;){if(!(o>=0&&o<514))return A.a(a,o)
if(!(a[o]===a1))break;--o}h=o+1
if(!(h<514))return A.a(a,h)
c=a[h]
p&2&&A.c(a)
a[h]=c-1
m&2&&A.c(r)
r[1]=h;++n
continue}++h
if(!(h>=0&&h<514))return A.a(a,h)
c=a[h]
p&2&&A.c(a)
a[h]=c-1
c=r[1]
m&2&&A.c(r)
r[1]=c+1;++n}return a1},
eb(a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=this
for(s=a0.f,r=a0.ax,q=r.$flags|0,p=0;p<=s;++p){q&2&&A.c(r)
if(!(p<12))return A.a(r,p)
r[p]=0}for(o=a0.y,n=0;n<=a1;++n){if(!(n<514))return A.a(o,n)
m=o[n]
if(!(m>=0&&m<12))return A.a(r,m)
l=r[m]
q&2&&A.c(r)
r[m]=l+1}for(q=a0.ay,m=q.$flags|0,k=0;s>0;--s){m&2&&A.c(q)
if(!(s<12))return A.a(q,s)
q[s]=k
k=k+r[s]>>>1}for(r=a0.b,l=r.$flags|0,j=a0.a,i=j.$flags|0,h=a0.e,g=h.$flags|0,f=0;f<256;++f){l&2&&A.c(r)
r[f]=0
i&2&&A.c(j)
j[f]=0
g&2&&A.c(h)
h[f]=0}for(e=a0.z,s=0;s<=a1;++s){if(!(s<514))return A.a(e,s)
d=e[s]
c=o[s]
l&2&&A.c(r)
if(!(d<256))return A.a(r,d)
r[d]=c}for(o=a0.r,f=0;f<=o;++f){if(!(f<256))return A.a(r,f)
b=r[f]
if(b!==0){if(!(b>=0&&b<12))return A.a(q,b)
a=q[b]
m&2&&A.c(q)
q[b]=a+1
i&2&&A.c(j)
j[f]=a
g&2&&A.c(h)
h[f]=(a|b<<16)>>>0}}},
jx(a,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this
b.f=a0
s=a.length
b.r=s-1
for(r=b.b,q=r.$flags|0,p=b.a,o=p.$flags|0,n=b.e,m=n.$flags|0,l=0;l<256;++l){q&2&&A.c(r)
r[l]=0
o&2&&A.c(p)
p[l]=0
m&2&&A.c(n)
n[l]=0}k=b.ax
B.D.O(k,0,12,0)
for(j=a0+1,i=k.$flags|0,l=0;l<s;++l){h=a[l]
if(h!==0){g=j-h
q&2&&A.c(r)
if(!(l<256))return A.a(r,l)
r[l]=g
if(!(g>=0&&g<12))return A.a(k,g)
f=k[g]
i&2&&A.c(k)
k[g]=f+1}}for(q=b.ay,j=q.$flags|0,e=a0,d=0;e>0;--e){j&2&&A.c(q)
if(!(e<12))return A.a(q,e)
q[e]=d
d=d+k[e]>>>1}for(l=0;l<s;++l){if(!(l<256))return A.a(r,l)
g=r[l]
if(g!==0){if(!(g>=0&&g<12))return A.a(q,g)
c=q[g]
j&2&&A.c(q)
q[g]=c+1
o&2&&A.c(p)
p[l]=c
m&2&&A.c(n)
n[l]=(c|g<<16)>>>0}}},
dY(a,b){var s,r,q,p,o,n,m,l,k=this,j=k.r,i=new Uint8Array(j)
for(s=k.f+1,r=k.b,q=0;q<j;++q){if(!(q<256))return A.a(r,q)
p=r[q]
p=p===0?0:s-p
if(!(q<j))return A.a(i,q)
i[q]=p}s=b+1
o=k.hx(a,s,i)
if(o>1&&o<B.a.q(k.r,2)){a.$flags&2&&A.c(a)
if(!(b<a.length))return A.a(a,b)
a[b]=o
return o+1}r=k.r
if(r>128)return-1
a.$flags&2&&A.c(a)
p=a.length
if(!(b<p))return A.a(a,b)
a[b]=128+r-1
for(q=0;q<r;q+=2){n=q+1
if(n<r){if(!(n<j))return A.a(i,n)
m=i[n]}else m=0
n=s+(q>>>1)
if(!(q<j))return A.a(i,q)
l=i[q]
if(!(n<p))return A.a(a,n)
a[n]=(l<<4|m)>>>0}return B.a.n(r+1,1)+1},
hx(a,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=a1.length
if(b<=2)return 0
s=new Uint32Array(13)
for(r=0,q=0;q<b;++q){p=a1[q]
if(!(p>=0&&p<13))return A.a(s,p)
s[p]=s[p]+1
if(p>r)r=p}for(o=0,p=0;p<=r;++p){if(!(p<13))return A.a(s,p)
n=s[p]
if(n>o)o=n}if(o===b||o===1)return 0
m=A.mH(6,b,r)
l=r+1
k=new Int16Array(l)
if(!A.mG(k,s,b,r,m,!1))return 0
j=A.lw(a,a0,k,r,m)
i=A.d5(m,l)
h=B.a.m(1,m)
h=new Uint8Array(h)
l=new Uint16Array(l)
i.bs(k,r,m,h,l,new Uint32Array(r+2))
g=new A.eh(A.k(a,0,null),a0+j)
f=b-1
e=f-1
if((b&1)!==0){d=i.bd(a1[f])
c=i.bd(a1[e])
f=e-1
d=i.aM(g,d,a1[f])
g.S()}else{c=i.bd(a1[f])
d=i.bd(a1[e])
f=e}if((b-2&2)!==0){--f
if(!(f>=0))return A.a(a1,f)
c=i.aM(g,c,a1[f]);--f
if(!(f>=0))return A.a(a1,f)
d=i.aM(g,d,a1[f])
g.S()}while(f>0){--f
c=i.aM(g,c,a1[f]);--f
if(!(f>=0))return A.a(a1,f)
d=i.aM(g,d,a1[f]);--f
if(!(f>=0))return A.a(a1,f)
c=i.aM(g,c,a1[f]);--f
if(!(f>=0))return A.a(a1,f)
d=i.aM(g,d,a1[f])
g.S()}g.N(0,c,m)
g.S()
g.N(0,d,m)
g.S()
return g.a1()-a0},
ft(a,b,c,d,e){var s,r,q,p,o,n,m,l,k=e-d
if(k<256||this.ch)return this.ez(a,b,c,d,e)
s=B.a.n(k+3,2)
r=b+6
for(q=0;q<4;++q){p=d+q*s
o=this.ez(a,r,c,p,q===3?e:p+s)
if(o>0)n=q<3&&o>65535
else n=!0
if(n)return-1
if(q<3){n=b+q*2
a.$flags&2&&A.c(a)
m=a.length
if(!(n>=0&&n<m))return A.a(a,n)
a[n]=o&255;++n
l=B.a.n(o,8)
if(!(n<m))return A.a(a,n)
a[n]=l&255}r+=o}return r-b},
ez(a,b,c,d,e){var s,r,q,p,o,n,m=new A.eh(A.k(a,0,null),b)
for(s=this.e,r=c.length,q=e;q>d;){p=0
for(;;){if(!(p<4&&q>d))break;--q
if(!(q>=0&&q<r))return A.a(c,q)
o=c[q]
if(!(o<256))return A.a(s,o)
n=s[o]
m.du(n&65535,n>>>16);++p}m.S()}return m.a1()-b}}
A.jd.prototype={
h0(a){var s,r,q,p=this,o=p.f+a,n=p.a,m=n.length,l=p.b,k=l.length
for(;;){if(!(o!==0&&p.e<p.d))break
s=p.e
if(!(s<m))return A.a(n,s)
r=n[s]
if(!(s<k))return A.a(l,s)
q=r+l[s]
if(o>=q){o-=q
p.e=s+1}else{p.f=o
return}}p.f=0}}
A.jl.prototype={
fH(a,b,c,d,e,f){var s,r,q=this,p=q.a
if(p!=null){s=p.d
s=s===0||q.b>=s}else s=!0
if(s)return c
s=q.e
if(d>=s){if(d>s)q.c7(p,d-s)
q.fa(p,d,e)}if(d<q.d||d>=q.e)return c
r=q.e-d
if(r<f)return c
if(c!==0){s=c-1
if(!(s>=0&&s<4096))return A.a(a,s)
s=r>a[s]&&c<4096}else s=!0
if(s){a.$flags&2&&A.c(a)
if(!(c<4096))return A.a(a,c)
a[c]=r
s=q.f
b.$flags&2&&A.c(b)
b[c]=s+3;++c}return c},
fa(a,b,c){var s,r,q,p,o,n,m,l=this,k=l.b
if(k>=a.d){l.e=l.d=4294967295
return}s=a.a
if(!(k<s.length))return A.a(s,k)
r=s[k]
s=a.b
if(!(k<s.length))return A.a(s,k)
q=s[k]
p=b+c
s=l.c
o=s<r?r-s:0
n=o===0?q-(s-r):q
if(o>=c){l.e=l.d=4294967295
l.c7(a,c)
return}s=b+o
l.d=s
s+=n
l.e=s
m=a.c
if(!(k<m.length))return A.a(m,k)
l.f=m[k]
if(s>p){l.e=p
l.c7(a,p-b)}else l.c7(a,o+n)},
c7(a,b){var s,r,q,p,o=this,n=o.c+b,m=a.a,l=m.length,k=a.b,j=k.length
for(;;){s=n!==0
if(!(s&&o.b<a.d))break
r=o.b
if(!(r<l))return A.a(m,r)
q=m[r]
if(!(r<j))return A.a(k,r)
p=q+k[r]
if(n>=p){n-=p
o.b=r+1}else{o.c=n
break}}if(!s||o.b===a.d)o.c=0}}
A.jc.prototype={
h1(a){var s,r,q,p,o
for(s=this.e,r=s.length,q=0;q<r;++q){p=s[q]
o=p<=a?0:p-a
s.$flags&2&&A.c(s)
s[q]=o}s=this.CW
this.CW=s>a+1?s-a:1},
jn(a,b,c){var s,r,q,p,o,n,m,l,k,j,i=this,h=B.a.m(1,i.c)-1
i.ay=4294967295
s=i.ch=0
for(r=i.y,q=i.a,p=i.x,o=b+q,n=b;n<c;){m=i.eC(a,n,c-n)
for(l=s;l<i.as;++l){if(!(l<64))return A.a(r,l)
k=n+r[l]
if(k<o)continue
j=k-q
p.ag()
p.ap(a,j,q)
i.c8((p.bl().b&h)>>>0,p.bl().a,j)}n+=m}},
fV(a,b,c,d,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this
a0.f=a0.e=a0.d=0
s=a0.a
r=s.length
q=e.a
p=e.d
o=s.$flags|0
n=c
m=0
l=0
for(;;){if(!(n<d&&l<r))break
k=d-n<1048576?d:n+1048576
j=k+1-B.a.B(1,p)
if(j>e.CW)e.CW=j
i=k-n
h=i<q?i:e.hZ(a,b,n,k,a0)
g=a0.d
if(l<g){if(!(l>=0&&l<r))return A.a(s,l)
f=s[l]
o&2&&A.c(s)
s[l]=f+m
m=h}else m+=i
l=g
n=k}},
hZ(c8,c9,d0,d1,d2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8=this,b9=d2.a,c0=b9.length,c1=d1-8,c2=b8.CW-1,c3=b8.b,c4=B.a.m(1,c3),c5=B.a.m(1,b8.c)-1,c6=b8.a,c7=d0+c6
b8.ay=4294967295
b8.ch=0
for(s=b9.$flags|0,r=d2.b,q=r.$flags|0,p=d2.c,o=p.$flags|0,n=b8.f,m=n.length,l=b8.e,k=l.length,j=b8.y,i=b8.z,h=b8.Q,g=b8.x,f=j.$flags|0,e=i.$flags|0,d=h.$flags|0,c=d0;c7<c1;){b=b8.eC(c8,c7,c1-c7)
a=b8.as
for(a0=0;a0<a;++a0){if(!(a0<64))return A.a(j,a0)
a1=c7+j[a0]-c6
g.ag()
g.ap(c8,a1,c6)
f&2&&A.c(j)
j[a0]=a1
a2=g.bl().b
e&2&&A.c(i)
i[a0]=(a2&c5)>>>0
a2=g.bl().a
d&2&&A.c(h)
h[a0]=a2}for(a2=c7+b,a0=0;a0<a;++a0){if(!(a0<64))return A.a(j,a0)
a1=j[a0]
a3=i[a0]
a4=h[a0]
if(a1<c){b8.c8(a3,a4,a1)
continue}a5=B.a.m(a3,c3)
for(a6=0,a7=0,a8=0,a9=-1,b0=0;b0<c4;++b0){b1=a5+b0
if(!(b1<k))return A.a(l,b1)
b2=l[b1]
if(!(b1<m))return A.a(n,b1)
if(n[b1]!==a4||b2<=b8.CW)continue
b3=b2-1
b4=A.qL(c8,c9,a1,b3,d1)
if(b4<c6)continue
b5=A.qM(c8,a1,c,b3,c2)
b6=b4+b5
if(b6>a6){a9=b3
a8=b5
a7=b4
a6=b6}}if(a9<0){b8.c8(a3,a4,a1)
continue}b7=d2.d
if(b7===c0){b9=d1-c
return b9<0?0:b9}s&2&&A.c(b9)
if(!(b7<c0))return A.a(b9,b7)
b9[b7]=a1-a8-c
q&2&&A.c(r)
if(!(b7<r.length))return A.a(r,b7)
r[b7]=a7+a8
o&2&&A.c(p)
if(!(b7<p.length))return A.a(p,b7)
p[b7]=a1-a9
d2.d=b7+1
b8.c8(a3,a4,a1)
c=a1+a7
if(c>a2){c7=c-b
break}}c7+=b}b9=d1-c
return b9<0?0:b9},
hT(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=f.ch,d=f.ay
for(s=f.ax,r=a.length,q=f.at,p=f.y,o=p.$flags|0,n=0,m=0;m<c;d=h){l=b+m
if(!(l>=0&&l<r))return A.a(a,l)
k=a[l]
l=k*2
j=l+1
if(!(j<512))return A.a(B.O,j)
i=(d&2147483647)*2+B.O[j]
h=i>>>0
if(!(l<512))return A.a(B.O,l)
l=B.O[l]
j=i>=4294967296?1:0
e=(((e&2147483647)*2|d>>>31)>>>0)+l+j>>>0;++m
if((e&s)>>>0===0&&(h&q)>>>0===0){g=n+1
o&2&&A.c(p)
if(!(n<64))return A.a(p,n)
p[n]=m
if(g===64){n=g
d=h
break}n=g}}f.ch=e
f.ay=d
f.as=n
return m},
eC(a,b,c){return this.hT(a,b,c)},
c8(a,b,c){var s,r=this,q=r.b,p=B.a.m(a,q),o=r.r
if(!(a>=0&&a<o.length))return A.a(o,a)
s=p+o[a]
p=r.e
p.$flags&2&&A.c(p)
if(!(s<p.length))return A.a(p,s)
p[s]=c+1
p=r.f
p.$flags&2&&A.c(p)
if(!(s<p.length))return A.a(p,s)
p[s]=b
p=o[a]
q=B.a.m(1,q)
o.$flags&2&&A.c(o)
o[a]=(p+1&q-1)>>>0}}
A.je.prototype={}
A.jh.prototype={
l(a){return"ZstdLiteralsException: "+this.a}}
A.jf.prototype={
dD(a,b,c,d,e,f){var s,r,q=this
q.a=e
q.b=f
if(b>=c)A.tx()
if(!(b>=0&&b<a.length))return A.a(a,b)
s=a[b]
r=s&3
if(r===0||r===1)return q.hG(a,b,c,d,r,s)
return q.hF(a,b,c,d,r,s)},
hG(a,b,c,d,e,f){var s,r,q,p,o,n,m=this,l=f>>>2&3
if((l&1)===0){s=f>>>3
r=1}else if(l===1){if(b+2>c)A.mr()
q=b+1
if(!(q>=0&&q<a.length))return A.a(a,q)
s=(f>>>4|a[q]<<4)>>>0
r=2}else{if(b+3>c)A.mr()
q=b+1
p=a.length
if(!(q>=0&&q<p))return A.a(a,q)
q=a[q]
o=b+2
if(!(o>=0&&o<p))return A.a(a,o)
s=(f>>>4|q<<4|a[o]<<12)>>>0
r=3}if(s>d)A.ot()
n=b+r
if(e===1){if(n>=c)A.u_()
q=m.a
p=m.b
if(!(n>=0&&n<a.length))return A.a(a,n)
B.d.O(q,p,p+s,a[n])
m.c=s
return r+1}if(n+s>c)A.tM()
q=m.a
p=m.b
B.d.F(q,p,p+s,a,n)
m.c=s
return r+s},
hF(a0,a1,a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this,a=a5>>>2&3
if(a<=1){s=10
r=3}else if(a===2){s=14
r=4}else{s=18
r=5}q=a1+r
if(q>a2)A.mr()
for(p=r-1,o=a0.length,n=0;p>=0;--p){m=a1+p
if(!(m>=0&&m<o))return A.a(a0,m)
n=n*256+a0[m]}l=B.a.B(1,s)-1
k=(B.a.q(n,16)&l)>>>0
j=(B.a.V(n,B.a.B(1,4+s))&l)>>>0
if(k>a3)A.ot()
if(j===0||q+j>a2)A.rP()
i=q+j
if(a4===2){q+=A.ve(a0,q,i,b.d,b.e)
b.w=!0}else if(!b.w)A.uo()
h=i-q
if(h<=0)A.tw()
if(a===0)A.oK(b.d,a0,q,h,b.a,b.b,k)
else{if(h<10)A.t1()
if(k<6)A.t2()
if(!(q>=0&&q<o))return A.a(a0,q)
m=a0[q]
g=q+1
if(!(g<o))return A.a(a0,g)
f=(m|a0[g]<<8)>>>0
g=q+2
if(!(g<o))return A.a(a0,g)
g=a0[g]
m=q+3
if(!(m<o))return A.a(a0,m)
e=(g|a0[m]<<8)>>>0
m=q+4
if(!(m<o))return A.a(a0,m)
m=a0[m]
g=q+5
if(!(g<o))return A.a(a0,g)
d=(m|a0[g]<<8)>>>0
if(f===0||e===0||d===0)A.tt()
c=6+f+e+d
if(c>=h)A.tu()
o=b.f
o.$flags&2&&A.c(o)
o[0]=q+6
o[1]=o[0]+f
o[2]=o[1]+e
o[3]=o[2]+d
m=b.r
m.$flags&2&&A.c(m)
m[0]=f
m[1]=e
m[2]=d
m[3]=h-c
A.uN(b.d,a0,o,m,b.a,b.b,k,k+3>>>2)}b.c=k
return r+j},
gj(a){return this.c}}
A.jg.prototype={
jw(a,b){var s,r,q
this.a.jx(a,b)
this.e=!0
s=a.length
r=s===256
q=0
for(;;){if(!(r&&q<s))break
if(!(q<s))return A.a(a,q)
r=a[q]!==0;++q}this.y=r},
aA(){var s,r=this
if(r.r){s=r.a
r.a=r.b
r.b=s}r.e=r.f
r.y=r.z},
jf(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
g.r=!1
g.f=g.e
s=g.y
g.z=s
r=e-d
if(!g.x){q=r<(s?6:g.w)
s=q}else s=!0
if(s)return A.bP(a,b,c,d,r,0)
if(f&&r>=40960)if(g.eT(c,d)+g.eT(c,e-4096)<=68)return A.bP(a,b,c,d,r,0)
s=r>=1024
q=s?1:0
p=r>=16384
o=p?1:0
if(g.as&&r<=1024&&g.y)return g.dt(a,b,c,d,e,3+q+o,r)
n=g.fg(c,d,e)
if(n===r)return A.bP(a,b,c,d,r,1)
if(n<=B.a.n(r,7)+4)return A.bP(a,b,c,d,r,0)
s=s?1:0
q=p?1:0
m=3+s+q
l=g.e?g.bY(g.a):-1
if(g.as&&r<=1024&&l>=0)return g.dt(a,b,c,d,e,m,r)
if(!g.b.fn(g.c,r))return A.bP(a,b,c,d,r,0)
s=b+m
k=g.b.dY(a,s)
if(k<0)return A.bP(a,b,c,d,r,0)
j=k+12>=r
if(l>=0)q=j||B.a.n(l,3)<=k+B.a.n(g.bY(g.b),3)
else q=!1
if(q)return g.dt(a,b,c,d,e,m,r)
if(j)return A.bP(a,b,c,d,r,0)
q=g.b
q.ch=g.y&&m===3
i=q.ft(a,s+k,c,d,e)
if(i<0)return A.bP(a,b,c,d,r,0)
h=k+i
if(h>=r-(B.a.n(r,g.Q)+2))return A.bP(a,b,c,d,r,0)
g.f=g.r=!0
g.z=!1
A.nM(a,b,r,h,m,2,g.b.ch)
return m+h},
dG(a,b,c,d){var s,r,q,p,o,n,m=this,l=d-c
if(l<=(m.y?6:63))return l
s=m.fg(b,c,d)
if(s===l)return 1
if(s<=B.a.n(l,7)+4)return l
r=m.e?m.bY(m.a):-1
if(!m.b.fn(m.c,l))return l
q=m.b.dY(a,0)
if(q<0)return l
p=B.a.n(m.bY(m.b),3)
if(r>=0){o=B.a.n(r,3)
if(o<l)n=o<=q+p||q+12>=l
else n=!1
if(n)return A.nL(o,l)}n=p+q
if(n>=l)return l
return A.nL(n,l)},
dt(a,b,c,d,e,f,g){var s,r=this,q=r.a
q.ch=r.y&&f===3
s=q.ft(a,b+f,c,d,e)
if(s<0||s>=g-(B.a.n(g,r.Q)+2))return A.bP(a,b,c,d,g,0)
A.nM(a,b,g,s,f,3,r.a.ch)
return f+s},
eT(a,b){var s,r,q,p,o,n,m=this.c
B.j.O(m,0,256,0)
for(s=a.length,r=m.$flags|0,q=0,p=0;p<4096;++p){o=b+p
if(!(o>=0&&o<s))return A.a(a,o)
o=a[o]
if(!(o<256))return A.a(m,o)
n=m[o]+1
r&2&&A.c(m)
m[o]=n
if(n>q)q=n}return q},
fg(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this.d
B.j.O(f,0,1024,0)
s=A.k(a,0,null)
r=c-8
for(q=f.$flags|0,p=b;p<=r;){o=s.getUint32(p,!0)
n=s.getUint32(p+4,!0)
m=o&255
l=f[m]
q&2&&A.c(f)
f[m]=l+1
l=256+(o>>>8&255)
f[l]=f[l]+1
l=512+(o>>>16&255)
f[l]=f[l]+1
l=768+(o>>>24)
if(!(l<1024))return A.a(f,l)
f[l]=f[l]+1
l=n&255
f[l]=f[l]+1
l=256+(n>>>8&255)
f[l]=f[l]+1
l=512+(n>>>16&255)
f[l]=f[l]+1
l=768+(n>>>24)
if(!(l<1024))return A.a(f,l)
f[l]=f[l]+1
p+=8
continue}for(m=a.length;p<c;p=k){k=p+1
if(!(p>=0&&p<m))return A.a(a,p)
l=a[p]
if(!(l<1024))return A.a(f,l)
j=f[l]
q&2&&A.c(f)
f[l]=j+1}for(q=this.c,m=q.$flags|0,i=0,h=0;h<256;++h){g=f[h]+f[256+h]+f[512+h]+f[768+h]
m&2&&A.c(q)
q[h]=g
if(g>i)i=g}return i},
bY(a){var s,r,q,p,o,n
for(s=a.b,r=this.c,q=0,p=0;p<256;++p){o=r[p]
if(o===0)continue
n=s[p]
if(n===0)return-1
q+=o*n}return q}}
A.ji.prototype={
a5(a,b,c){if(this.R8!==0)return b
return a-b>c?a-c:b},
eV(a,b){return this.p4>this.a5(a,b,B.a.B(1,this.a.b))},
ag(){var s=this,r=s.b
B.j.O(r,0,r.length,0)
r=s.c
B.j.O(r,0,r.length,0)
r=s.cx
B.j.O(r,0,r.length,0)
r=s.db
B.d.O(r,0,r.length,0)
s.CW=s.p2=0
r=s.ch
B.j.O(r,0,r.length,0)
s.R8=0},
gh2(){var s=this.a
if(s.a>=4)return this.as+1
return A.jk(s)?B.a.m(1,s.d):1},
jF(a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=d.a,b=c.c,a=b+3,a0=c.d,a1=a0+1
if(a1>a)a=a1
s=a<31&&a4-a3>B.a.m(1,a)?a4-B.a.m(1,a):a3
d.R8=a4
r=a4-8
if(r<=s){d.CW=d.p2=a4
return}q=A.k(a2,0,null)
c=c.a
if(c===0)for(c=r+2,b=d.b,a0=d.f,p=d.e,o=b.$flags|0,n=s;m=n+3,m<c;n=m){l=A.D(q,n,a0,p)
o&2&&A.c(b)
if(!(l<b.length))return A.a(b,l)
b[l]=n+1}else if(c===1){k=64-b
j=64-a0
for(c=d.b,b=c.$flags|0,a0=d.c,p=d.f,o=a0.$flags|0,n=s;m=n+3,m-1<=r;n=m){l=A.D(q,n,8,k)
i=n+1
b&2&&A.c(c)
if(!(l<c.length))return A.a(c,l)
c[l]=i
l=A.D(q,n,p,j)
o&2&&A.c(a0)
if(!(l<a0.length))return A.a(a0,l)
a0[l]=i
continue}}else{c=d.at
if(c===0)d.d1(q,s,r)
else if(c===1){h=B.a.m(1,a0)-1
for(c=d.f,b=d.e,a0=d.c,p=d.b,o=p.length,l=a0.$flags|0,i=p.$flags|0,n=s;n<r;){g=A.D(q,n,c,b)
f=(n&h)>>>0
if(!(g<o))return A.a(p,g)
e=p[g]
l&2&&A.c(a0)
if(!(f>=0&&f<a0.length))return A.a(a0,f)
a0[f]=e;++n
i&2&&A.c(p)
p[g]=n}}else for(n=s;n<r;)n+=d.eJ(a2,q,n,r,s,a4)}d.CW=d.p2=a4},
il(c3,c4,c5,c6,c7,c8,c9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8=this,b9=c6-8,c0=b8.a,c1=B.a.B(1,c0.b),c2=b8.a5(c6,c7,c1)
c0=c0.f
s=c0+(c0===0?1:0)+1
c0=b8.p4
r=c5===(c2>c0?c2:c0)&&c2>=c0?c5+1:c5
q=c9[0]
p=c9[1]
o=b8.a5(r,c7,c1)
n=r-(o>c0?o:c0)
m=b8.b
l=b8.f
k=b8.e
if(p>n){j=p
p=0}else j=0
if(q>n){i=q
q=0}else i=0
for(c0=m.length,o=c3.length,h=m.$flags|0,g=c5;;){f=r+128
e=r+1
d=r+s
c=d+1
if(c>=b9)break
b=A.D(c4,r,l,k)
a=A.D(c4,e,l,k)
if(!(b<c0))return A.a(m,b)
a0=m[b]
a1=q>0
a2=s
do{m.$flags&2&&A.c(m)
if(!(b>=0&&b<c0))return A.a(m,b)
m[b]=r+1
a5=d-q
a6=0
a7=0
if(c4.getUint32(d,!0)===c4.getUint32(a5,!0)&&a1){if(a5>c7){a1=d-1
if(!(a1>=0&&a1<o))return A.a(c3,a1)
a1=c3[a1]
a8=a5-1
if(!(a8>=0&&a8<o))return A.a(c3,a8)
a8=a1===c3[a8]
a1=a8}else a1=!1
a6=a1?1:0
a9=d-a6
b0=a5-a6
a6+=4
m.$flags&2&&A.c(m)
if(!(a>=0&&a<c0))return A.a(m,a)
m[a]=e+1
a3=r
r=a9
a4=b0
a7=1
break}a4=a0-1
if(a4>=c2&&c4.getUint32(r,!0)===c4.getUint32(a4,!0)){m.$flags&2&&A.c(m)
if(!(a>=0&&a<c0))return A.a(m,a)
m[a]=e+1
a3=r
break}if(!(a>=0&&a<c0))return A.a(m,a)
a0=m[a]
b1=A.D(c4,d,l,k)
m.$flags&2&&A.c(m)
m[a]=e+1
a4=a0-1
if(a4>=c2&&c4.getUint32(e,!0)===c4.getUint32(a4,!0)){if(a2<=4){m.$flags&2&&A.c(m)
if(!(b1<c0))return A.a(m,b1)
m[b1]=d+1}a3=e
r=a3
break}if(!(b1<c0))return A.a(m,b1)
a0=m[b1]
a=A.D(c4,c,l,k)
b2=d+a2
b3=c+a2
if(b2>=f){++a2
f+=128}if(b3<b9){b=b1
e=c
c=b3
r=d
d=b2
continue}else{a3=e
r=d
a4=-1
break}}while(!0)
if(a4<0)break
b4=a3+2
if(a7===0){b5=r-a4
a7=b5+3
a6=4
for(;;){a1=!1
if(r>g)if(a4>c2){a1=r-1
if(!(a1>=0&&a1<o))return A.a(c3,a1)
a1=c3[a1]
a5=a4-1
if(!(a5>=0&&a5<o))return A.a(c3,a5)
a5=a1===c3[a5]
a1=a5}if(!a1)break;--r;--a4;++a6}p=q
q=b5}a6+=b8.a0(c3,c4,r+a6,a4+a6,c6)
c8.ad(0,c3,g,r-g,a7,a6-3)
r+=a6
if(r<=b9){a1=A.D(c4,b4,l,k)
h&2&&A.c(m)
if(!(a1<c0))return A.a(m,a1)
m[a1]=b4+1
a1=A.D(c4,r-2,l,k)
if(!(a1<c0))return A.a(m,a1)
m[a1]=r-1
g=r
for(;;){if(!(p>0&&r<=b9&&c4.getUint32(r,!0)===c4.getUint32(r-p,!0)))break
b6=4+b8.a0(c3,c4,r+4,r-p+4,c6)
a1=A.D(c4,r,l,k)
if(!(a1<c0))return A.a(m,a1)
m[a1]=r+1
r+=b6
c8.ad(0,c3,g,0,1,b6-3)
g=r
b7=p
p=q
q=b7}}else g=r}c8.bv(c3,g,c6)
c0=q!==0
o=c0?q:i
c9.$flags&2&&A.c(c9)
if(0>=3)return A.a(c9,0)
c9[0]=o
if(p!==0)c0=p
else c0=i!==0&&c0?i:j
if(1>=3)return A.a(c9,1)
c9[1]=c0
c0=c9[2]
c9.$flags&2&&A.c(c9)
c9[2]=c0},
im(c5,c6,c7,c8,c9,d0,d1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0=this,c1=c8-8,c2=c0.a,c3=c0.a5(c8,c9,B.a.B(1,c2.b)),c4=c0.p4
if(c3>c4)c4=c3
c2=c2.f
s=c2+(c2===0?1:0)+1
r=c0.b
q=c0.f
p=c0.e
o=d1[0]
n=d1[1]
m=c7-c3
if(n>=m){l=n
n=0}else l=0
if(o>=m){k=o
o=0}else k=0
for(c2=r.length,j=c4-4,i=c5.length,h=c7,g=h;;){f=h+128
e=h+1
d=h+s
c=d+1
if(c>=c1)break
b=A.D(c6,h,q,p)
a=A.D(c6,e,q,p)
if(!(b<c2))return A.a(r,b)
a0=r[b]-1
a1=o>0
a2=s
do{a5=d-o
r.$flags&2&&A.c(r)
if(!(b>=0&&b<c2))return A.a(r,b)
r[b]=h+1
if(a1)a6=(a5<=j||a5>c4)&&c6.getUint32(d,!0)===c6.getUint32(a5,!0)
else a6=!1
a7=0
a8=0
if(a6){a1=d-1
if(!(a1>=0&&a1<i))return A.a(c5,a1)
a1=c5[a1]
a6=a5-1
if(!(a6>=0&&a6<i))return A.a(c5,a6)
a7=a1===c5[a6]?1:0
a9=d-a7
b0=a5-a7
a7+=4
a3=h
h=a9
a4=b0
a8=1
break}if(a0>=c3&&c6.getUint32(h,!0)===c6.getUint32(a0,!0)){a3=h
a4=a0
break}if(!(a>=0&&a<c2))return A.a(r,a)
a0=r[a]-1
b1=A.D(c6,d,q,p)
r.$flags&2&&A.c(r)
r[a]=e+1
if(a0>=c3&&c6.getUint32(e,!0)===c6.getUint32(a0,!0)){a3=e
e=d
a4=a0
a=b1
h=a3
break}if(!(b1<c2))return A.a(r,b1)
a0=r[b1]-1
a=A.D(c6,c,q,p)
b2=d+a2
b3=c+a2
if(b2>=f){++a2
f+=128}if(b3<c1){b=b1
e=c
c=b3
h=d
d=b2
continue}else{a3=e
e=c
h=d
a4=-1
break}}while(!0)
if(a4<0)break
b4=a3+2
if(a8===0){b5=a3-a4
a8=b5+3
b6=a4<c4?c3:c4
a7=4
for(;;){a1=!1
if(h>g)if(a4>b6){a1=h-1
if(!(a1>=0&&a1<i))return A.a(c5,a1)
a1=c5[a1]
a6=a4-1
if(!(a6>=0&&a6<i))return A.a(c5,a6)
a6=a1===c5[a6]
a1=a6}if(!a1)break;--h;--a4;++a7}n=o
o=b5}a7+=c0.a0(c5,c6,h+a7,a4+a7,c8)
d0.ad(0,c5,g,h-g,a8,a7-3)
h+=a7
if(e<h){r.$flags&2&&A.c(r)
if(!(a>=0&&a<c2))return A.a(r,a)
r[a]=e+1}if(h<=c1){a1=A.D(c6,b4,q,p)
r.$flags&2&&A.c(r)
if(!(a1<c2))return A.a(r,a1)
r[a1]=b4+1
a1=A.D(c6,h-2,q,p)
r.$flags&2&&A.c(r)
if(!(a1<c2))return A.a(r,a1)
r[a1]=h-1
for(g=h;h<=c1;g=h,b7=n,n=o,o=b7){b8=h-n
if(n!==0){a1=c0.p4
a1=b8<a1&&b8>a1-4||c6.getUint32(b8,!0)!==c6.getUint32(h,!0)}else a1=!0
if(a1)break
b9=4+c0.a0(c5,c6,h+4,b8+4,c8)
a1=A.D(c6,h,q,p)
r.$flags&2&&A.c(r)
if(!(a1<c2))return A.a(r,a1)
r[a1]=h+1
h+=b9
d0.ad(0,c5,g,0,1,b9-3)}}else g=h}d0.bv(c5,g,c8)
if(k!==0&&o!==0)l=k
c2=o!==0?o:k
d1.$flags&2&&A.c(d1)
if(0>=3)return A.a(d1,0)
d1[0]=c2
c2=n!==0?n:l
if(1>=3)return A.a(d1,1)
d1[1]=c2},
ij(b8,b9,c0,c1,c2,c3,c4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3=this,b4=c1-8,b5=b3.a,b6=b3.a5(c1,c2,B.a.B(1,b5.b)),b7=b3.p4
if(b6>b7)b7=b6
s=64-b5.c
r=64-b5.d
q=c4[0]
p=c4[1]
for(b5=b8.length,o=b3.b,n=o.length,m=o.$flags|0,l=b3.f,k=b3.c,j=k.length,i=k.$flags|0,h=c0,g=h;h<b4;){f=A.D(b9,h,l,r)
e=A.D(b9,h,8,s)
if(!(f<j))return A.a(k,f)
d=k[f]-1
if(!(e<n))return A.a(o,e)
c=o[e]-1
b=h+1
i&2&&A.c(k)
k[f]=b
m&2&&A.c(o)
o[e]=b
a=b-q
a0=b3.p4
if(!(a<a0&&a>a0-4)&&q<=b-b6&&b9.getUint32(a,!0)===b9.getUint32(b,!0)){a1=4+b3.a0(b8,b9,h+5,a+4,c1)
c3.ad(0,b8,g,b-g,1,a1-3)}else{if(c>b6&&b9.getUint32(c,!0)===b9.getUint32(h,!0)&&b9.getUint32(c+4,!0)===b9.getUint32(h+4,!0)){a1=8+b3.a0(b8,b9,h+8,c+8,c1)
a2=c<b7?b6:b7
a3=c
b=h
for(;;){a0=!1
if(b>g)if(a3>a2){a0=b-1
if(!(a0>=0&&a0<b5))return A.a(b8,a0)
a0=b8[a0]
a4=a3-1
if(!(a4>=0&&a4<b5))return A.a(b8,a4)
a4=a0===b8[a4]
a0=a4}if(!a0)break;--b;--a3;++a1}a5=b-a3
c3.ad(0,b8,g,b-g,a5+3,a1-3)}else if(d>b6&&b9.getUint32(d,!0)===b9.getUint32(h,!0)){a6=A.D(b9,b,8,s)
if(!(a6<n))return A.a(o,a6)
a7=o[a6]-1
o[a6]=h+2
if(a7>b6&&b9.getUint32(a7,!0)===b9.getUint32(b,!0)&&b9.getUint32(a7+4,!0)===b9.getUint32(b+4,!0)){a1=8+b3.a0(b8,b9,h+9,a7+8,c1)
a3=a7}else{a1=4+b3.a0(b8,b9,h+4,d+4,c1)
a3=d
b=h}a2=a3<b7?b6:b7
for(;;){a0=!1
if(b>g)if(a3>a2){a0=b-1
if(!(a0>=0&&a0<b5))return A.a(b8,a0)
a0=b8[a0]
a4=a3-1
if(!(a4>=0&&a4<b5))return A.a(b8,a4)
a4=a0===b8[a4]
a0=a4}if(!a0)break;--b;--a3;++a1}a5=b-a3
c3.ad(0,b8,g,b-g,a5+3,a1-3)}else{h+=B.a.n(h-g,8)+1
continue}p=q
q=a5}b+=a1
if(b<=b4){a8=h+2
a0=A.D(b9,a8,8,s)
a4=a8+1
if(!(a0<n))return A.a(o,a0)
o[a0]=a4
a0=A.D(b9,b-2,8,s)
a9=b-1
if(!(a0<n))return A.a(o,a0)
o[a0]=a9
a0=A.D(b9,a8,l,r)
if(!(a0<j))return A.a(k,a0)
k[a0]=a4
a9=A.D(b9,a9,l,r)
if(!(a9<j))return A.a(k,a9)
k[a9]=b
for(h=b,g=h;h<=b4;g=h,b0=p,p=q,q=b0){b1=h-p
a0=b3.p4
if(b1<a0&&b1>a0-4||p>h-b6||b9.getUint32(b1,!0)!==b9.getUint32(h,!0))break
b2=4+b3.a0(b8,b9,h+4,b1+4,c1)
c3.ad(0,b8,g,0,1,b2-3)
a0=A.D(b9,h,l,r)
a4=h+1
if(!(a0<j))return A.a(k,a0)
k[a0]=a4
a0=A.D(b9,h,8,s)
if(!(a0<n))return A.a(o,a0)
o[a0]=a4
h+=b2}}else{h=b
g=h}}c4.$flags&2&&A.c(c4)
if(0>=3)return A.a(c4,0)
c4[0]=q
if(1>=3)return A.a(c4,1)
c4[1]=p
c3.bv(b8,g,c1)},
ii(c5,c6,c7,c8,c9,d0,d1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8=this,b9=c8-8,c0=b8.a,c1=B.a.B(1,c0.b),c2=b8.a5(c8,c9,c1),c3=64-c0.c,c4=64-c0.d
c0=b8.p4
s=c7===(c2>c0?c2:c0)&&c2>=c0?c7+1:c7
r=d1[0]
q=d1[1]
p=b8.a5(s,c9,c1)
o=s-(p>c0?p:c0)
if(q>o){n=q
q=0}else n=0
if(r>o){m=r
r=0}else m=0
for(c0=b8.b,p=c0.length,l=b8.f,k=b8.c,j=k.length,i=c0.$flags|0,h=k.$flags|0,g=c5.length,f=c7;;){e=s+256
d=s+1
if(d>b9)break
c=A.D(c6,s,8,c3)
if(!(c<p))return A.a(c0,c)
b=c0[c]
a=r>0
a0=1
a1=0
do{a4=A.D(c6,s,l,c4)
if(!(a4<j))return A.a(k,a4)
a5=k[a4]
a2=s+1
i&2&&A.c(c0)
if(!(c>=0&&c<p))return A.a(c0,c)
c0[c]=a2
h&2&&A.c(k)
k[a4]=a2
a6=-1
a7=!1
if(a&&c6.getUint32(a2-r,!0)===c6.getUint32(a2,!0)){a3=4+b8.b1(c5,c6,a2+4,a2-r+4,c8)
d0.ad(0,c5,f,a2-f,1,a3-3)
a7=!0
break}a1=A.D(c6,d,8,c3)
if(b!==0){a8=b-1
a8=a8>=c2&&c6.getUint32(a8,!0)===c6.getUint32(s,!0)&&c6.getUint32(a8+4,!0)===c6.getUint32(s+4,!0)}else a8=!1
if(a8){a6=b-1
a3=8+b8.b1(c5,c6,s+8,a6+8,c8)
a2=s
for(;;){a=!1
if(a2>f)if(a6>c2){a=a2-1
if(!(a>=0&&a<g))return A.a(c5,a)
a=c5[a]
a8=a6-1
if(!(a8>=0&&a8<g))return A.a(c5,a8)
a8=a===c5[a8]
a=a8}if(!a)break;--a2;--a6;++a3}break}if(!(a1<p))return A.a(c0,a1)
a9=c0[a1]
if(a5!==0){a8=a5-1
a8=a8>=c2&&c6.getUint32(a8,!0)===c6.getUint32(s,!0)}else a8=!1
if(a8){a6=a5-1
a3=4+b8.b1(c5,c6,s+4,a6+4,c8)
b0=a9-1
if(b0>c2&&c6.getUint32(b0,!0)===c6.getUint32(d,!0)&&c6.getUint32(b0+4,!0)===c6.getUint32(d+4,!0)){b1=8+b8.b1(c5,c6,d+8,b0+8,c8)
if(b1>a3){a3=b1
a6=b0
a2=d}else a2=s}else a2=s
for(;;){a=!1
if(a2>f)if(a6>c2){a=a2-1
if(!(a>=0&&a<g))return A.a(c5,a)
a=c5[a]
a8=a6-1
if(!(a8>=0&&a8<g))return A.a(c5,a8)
a8=a===c5[a8]
a=a8}if(!a)break;--a2;--a6;++a3}break}if(d>=e){++a0
e+=256}b2=d+a0
if(b2<=b9){b=a9
c=a1
s=d
d=b2
continue}else{a2=d
d=b2
a3=0
break}}while(!0)
if(!a7){if(a6<0)break
b3=a2-a6
if(a0<4){if(!(a1>=0&&a1<p))return A.a(c0,a1)
c0[a1]=d+1}d0.ad(0,c5,f,a2-f,b3+3,a3-3)
q=r
r=b3}a2+=a3
if(a2<=b9){b4=s+2
a=A.D(c6,b4,8,c3)
a8=b4+1
if(!(a<p))return A.a(c0,a)
c0[a]=a8
a=A.D(c6,a2-2,8,c3)
b5=a2-1
if(!(a<p))return A.a(c0,a)
c0[a]=b5
a=A.D(c6,b4,l,c4)
if(!(a<j))return A.a(k,a)
k[a]=a8
b5=A.D(c6,b5,l,c4)
if(!(b5<j))return A.a(k,b5)
k[b5]=a2
s=a2
f=s
for(;;){if(!(s<=b9&&q>0&&c6.getUint32(s,!0)===c6.getUint32(s-q,!0)))break
b6=4+b8.b1(c5,c6,s+4,s-q+4,c8)
a=A.D(c6,s,l,c4)
a8=s+1
if(!(a<j))return A.a(k,a)
k[a]=a8
a=A.D(c6,s,8,c3)
if(!(a<p))return A.a(c0,a)
c0[a]=a8
d0.ad(0,c5,f,0,1,b6-3)
s+=b6
f=s
b7=q
q=r
r=b7}}else{s=a2
f=s}}d0.bv(c5,f,c8)
c0=r!==0
p=c0?r:m
d1.$flags&2&&A.c(d1)
if(0>=3)return A.a(d1,0)
d1[0]=p
if(q!==0)c0=q
else c0=m!==0&&c0?m:n
if(1>=3)return A.a(d1,1)
d1[1]=c0},
ih(b2,b3,b4,b5,b6,b7,b8,b9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=a9.at===0?8:0,b1=b5-4-4-b0
b0=a9.a
s=b0.r
r=a9.p4
q=b4===(b6>r?b6:r)?b4+1:b4
if(a9.p2<b6)a9.p2=b6
p=b8[0]
o=b8[1]
n=B.a.B(1,b0.b)
m=q<n?q:n
l=0
k=0
if(!a9.RG){if(o>m){k=o
o=0}if(p>m){l=p
p=0}}for(b0=s>0,r=s===2,j=b4;q<b1;){i=q+1
h=i-p
g=p>0
f=!1
if(g)if(h>=(a9.RG?a9.a5(i,b6,n):b6)){e=a9.p4
e=!(h<e&&h>e-4)&&b3.getUint32(h,!0)===b3.getUint32(i,!0)
f=e}d=f?4+a9.a0(b2,b3,i+4,h+4,b5):0
c=1
if(!f||b0){b=a9.dm(b2,b3,q,b6,b5)
if(b>d){a=a9.p3+3
i=q
d=b}else a=c
if(d<4){a0=B.a.n(q-j,8)
a9.rx=(a9.RG?a0:a0+1)>8
q+=a0+1
continue}for(;;){if(!(b0&&q<b1)){c=a
break}A:{++q
a1=q-p
e=!1
if(g)if(a1>=(a9.RG?a9.a5(q,b6,n):b6)){e=a9.p4
e=!(a1<e&&a1>e-4)&&b3.getUint32(a1,!0)===b3.getUint32(q,!0)}if(e){a2=4+a9.a0(b2,b3,q+4,a1+4,b5)
if(a2*3>d*3-(B.a.gC(a)-1)+1){i=q
a=c
d=a2}}a3=a9.dm(b2,b3,q,b6,b5)
if(a3>=4&&a3*4-(B.a.gC(a9.p3+3)-1)>d*4-(B.a.gC(a)-1)+4){a=a9.p3+3
i=q
d=a3
break A}if(r&&q<b1){++q
a4=q-p
e=!1
if(g)if(a4>=(a9.RG?a9.a5(q,b6,n):b6)){e=a9.p4
e=!(a4<e&&a4>e-4)&&b3.getUint32(a4,!0)===b3.getUint32(q,!0)}if(e){a2=4+a9.a0(b2,b3,q+4,a4+4,b5)
if(a2*4>d*4-(B.a.gC(a)-1)+1){i=q
a=c
d=a2}}a5=a9.dm(b2,b3,q,b6,b5)
if(a5>=4&&a5*4-(B.a.gC(a9.p3+3)-1)>d*4-(B.a.gC(a)-1)+7){a=a9.p3+3
i=q
d=a5
break A}c=a}else c=a
break}}if(c>3){a6=c-3
a7=i-a6
g=a9.p4
if(a7<g)g=b6
else if(b6>g)g=b6
a8=A.qP(b2,i,a7,j,g)
i-=a8
d+=a8
o=p
p=a6}}a9.rx=!1
b7.ad(0,b2,j,i-j,c,d-3)
b8.$flags&2&&A.c(b8)
if(0>=3)return A.a(b8,0)
b8[0]=p
if(1>=3)return A.a(b8,1)
b8[1]=o
q=a9.i3(b2,b3,i+d,b1,b6,b5,b7,b8)
p=b8[0]
o=b8[1]
j=q}b7.bv(b2,j,b5)
b0=p!==0
r=b0?p:l
b8.$flags&2&&A.c(b8)
if(0>=3)return A.a(b8,0)
b8[0]=r
if(o!==0)b0=o
else b0=l!==0&&b0?l:k
if(1>=3)return A.a(b8,1)
b8[1]=b0},
i3(a,b,c,d,e,f,g,h){var s,r,q,p,o,n,m=this
for(s=h.$flags|0,r=m.a.b;c<=d;){q=h[1]
p=c-q
o=!0
if(q!==0)if(p>=(m.RG?m.a5(c,e,B.a.B(1,r)):e)){o=m.p4
o=p<o&&p>o-4||b.getUint32(p,!0)!==b.getUint32(c,!0)}if(o)break
n=4+m.a0(a,b,c+4,p+4,f)
o=h[0]
s&2&&A.c(h)
h[1]=o
h[0]=q
g.ad(0,a,c,0,1,n-3)
c+=n}return c},
dm(a,b,c,d,e){var s=this,r=s.at
if(r===2)return s.ho(a,b,c,d,e)
return r===1?s.hn(a,b,c,d,e):s.hm(a,b,c,d,e)},
hn(a,b,c,d,e){var s,r,q,p,o,n,m=this,l=m.a,k=m.a5(c,d,B.a.B(1,l.b)),j=B.a.m(1,l.d),i=j-1,h=c>j?c-j:0,g=B.a.B(1,l.e),f=m.i8(b,c)-1
l=m.c
s=l.length
r=c+4
q=3
p=0
for(;;){if(!(f>=k&&g>0))break;--g
if(f<m.p4)o=b.getUint32(f,!0)===b.getUint32(c,!0)?4+m.b1(a,b,r,f+4,e):0
else o=b.getUint32(f+q-3,!0)===b.getUint32(c+q-3,!0)?m.b1(a,b,c,f,e):0
if(o>q){p=c-f
if(c+o>=e){q=o
break}q=o}if(f<=h)break
n=(f&i)>>>0
if(!(n>=0&&n<s))return A.a(l,n)
f=l[n]-1}m.p3=p
return q},
i8(a,b){var s,r,q,p,o,n,m,l,k,j,i=this,h=B.a.m(1,i.a.d)-1,g=i.p2
for(s=i.f,r=i.e,q=i.c,p=i.b,o=p.length,n=q.$flags|0,m=p.$flags|0;g<b;){l=A.D(a,g,s,r)
k=(g&h)>>>0
if(!(l<o))return A.a(p,l)
j=p[l]
n&2&&A.c(q)
if(!(k>=0&&k<q.length))return A.a(q,k)
q[k]=j;++g
m&2&&A.c(p)
p[l]=g
if(i.rx)break}i.p2=b
s=A.D(a,b,s,r)
if(!(s<o))return A.a(p,s)
return p[s]},
hp(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=this,a2=a1.a5(a5,a6,B.a.B(1,a1.a.b))
a1.i7(a4,a5)
s=A.D(a4,a5,a1.f,a1.Q)
r=s>>>8
q=s&255
p=a1.db
o=B.a.B(r,a1.r)
n=(o^a1.dx)>>>0
m=p.length
if(!(n<m))return A.a(p,n)
l=p[n]
k=a1.d
j=a4.getUint32(a5,!0)
n=a1.cx
i=n.length
h=a1.x
g=a1.w
f=3
e=0
d=0
for(;;){if(!(d<g&&k>0))break
A:{c=(l+d&h)>>>0
if(c!==0){b=o+c
if(!(b<m))return A.a(p,b)
b=p[b]!==q}else b=!0
if(b)break A
b=o+c
if(!(b<i))return A.a(n,b)
a=n[b]-1
if(a<a2)break;--k
if(a4.getUint32(a+f-3,!0)!==j)break A
a0=a1.b1(a3,a4,a5,a,a7)
if(a0>f){e=a5-a
b=a5+a0
if(b>=a7){f=a0
break}j=a4.getUint32(b-3,!0)
f=a0}}++d}a1.eI(r,q,a5)
a1.p2=a5+1
a1.p3=e
return f},
hm(a,b,c,d,e){return this.hp(a,b,c,d,e)},
ho(a,b,c,d,e){var s=this
s.p3=0
if(c<s.p2)return 0
s.iQ(b,c)
return s.iD(a,b,c,d,e)},
iQ(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=f.p2
for(s=f.f,r=f.e,q=f.as,p=f.c,o=f.b,n=o.length,m=p.$flags|0,l=o.$flags|0;e<b;){k=A.D(a,e,s,r)
j=e+2
i=(j&q)<<1>>>0
if(!(k<n))return A.a(o,k)
h=o[k]
m&2&&A.c(p)
g=p.length
if(!(i<g))return A.a(p,i)
p[i]=h
h=i+1
if(!(h<g))return A.a(p,h)
p[h]=1
l&2&&A.c(o)
o[k]=j;++e}f.p2=b},
iD(b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=this,a6=A.D(b5,b6,a5.f,a5.e),a7=b6+2,a8=a5.a5(b6,b7,B.a.B(1,a5.a.b))+2,a9=a5.as,b0=a9>=a7?0:a7-a9,b1=b0>a8?b0:a8,b2=a5.d,b3=a5.b
if(!(a6<b3.length))return A.a(b3,a6)
s=b3[a6]
r=a5.c
q=r.$flags|0
p=r.length
o=b2
n=0
for(;;){m=s>b1
if(m){l=((s&a9)<<1>>>0)+1
if(!(l<p))return A.a(r,l)
l=r[l]===1&&o>1}else l=!1
if(!l)break
m=(s&a9)<<1>>>0
l=m+1
q&2&&A.c(r)
if(!(l<p))return A.a(r,l)
r[l]=n
if(!(m<p))return A.a(r,m)
k=r[m];--o
n=s
s=k}if(m){m=((s&a9)<<1>>>0)+1
if(!(m<p))return A.a(r,m)
m=r[m]===1}else m=!1
if(m){j=(s&a9)<<1>>>0
q&2&&A.c(r)
if(!(j<p))return A.a(r,j)
r[j]=0
m=j+1
if(!(m<p))return A.a(r,m)
r[m]=0}for(s=n;s!==0;s=i){m=((s&a9)<<1>>>0)+1
if(!(m<p))return A.a(r,m)
i=r[m]
a5.iK(b4,b5,s,b7,b8,o,b1);++o}h=(a7&a9)<<1>>>0
g=h+1
f=a7+9
s=b3[a6]
b3.$flags&2&&A.c(b3)
b3[a6]=a7
b3=b4.length
e=b2
d=h
c=0
b=0
a=0
a0=0
a1=999999999
for(;;){if(!(e>0&&s>a8))break;--e
a2=s-2
a3=(s&a9)<<1>>>0
a4=c<b?c:b
a4+=a5.a0(b4,b5,b6+a4,a2+a4,b8)
if(a4>a){if(a4>f-s)f=s+a4
if(4*(a4-a)>B.a.gC(a7-s+1)-1-(B.a.gC(a1)-1)){a0=b6-a2
a1=a0+3
a=a4}if(b6+a4===b8)break}m=a2+a4
if(!(m>=0&&m<b3))return A.a(b4,m)
m=b4[m]
l=b6+a4
if(!(l>=0&&l<b3))return A.a(b4,l)
if(m<b4[l]){q&2&&A.c(r)
if(!(d>=0&&d<p))return A.a(r,d)
r[d]=s
if(s<=b0){d=-1
break}d=a3+1
if(!(d<p))return A.a(r,d)
s=r[d]
c=a4}else{q&2&&A.c(r)
if(!(g>=0&&g<p))return A.a(r,g)
r[g]=s
if(s<=b0){g=-1
break}if(!(a3<p))return A.a(r,a3)
s=r[a3]
b=a4
g=a3}}if(d>=0){q&2&&A.c(r)
if(!(d<p))return A.a(r,d)
r[d]=0}if(g>=0){q&2&&A.c(r)
if(!(g<p))return A.a(r,g)
r[g]=0}a5.p2=f-8-2
a5.p3=a0
return a},
iK(a3,a4,a5,a6,a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=this,a1=a5-2,a2=a0.p4
a2=a1<a2?a2:a7
s=B.a.B(1,a0.a.b)
r=a6+2
q=a5-r>s?a5-s:r
p=a0.as
o=(a5&p)<<1>>>0
n=o+1
m=a0.c
l=m.length
if(!(o<l))return A.a(m,o)
k=m[o]
j=m.$flags|0
i=a3.length
h=o
g=0
f=0
for(;;){if(!(a8>0&&k>q))break;--a8
e=k-2
d=(k&p)<<1>>>0
c=g<f?g:f
c+=a0.a0(a3,a4,a1+c,e+c,a2)
b=a1+c
if(b===a2)break
a=e+c
if(!(a>=0&&a<i))return A.a(a3,a)
a=a3[a]
if(!(b>=0&&b<i))return A.a(a3,b)
if(a<a3[b]){j&2&&A.c(m)
if(!(h>=0&&h<l))return A.a(m,h)
m[h]=k
if(k<=a9){h=-1
break}h=d+1
if(!(h<l))return A.a(m,h)
k=m[h]
g=c}else{j&2&&A.c(m)
if(!(n>=0&&n<l))return A.a(m,n)
m[n]=k
if(k<=a9){n=-1
break}if(!(d<l))return A.a(m,d)
k=m[d]
f=c
n=d}}if(h>=0){j&2&&A.c(m)
if(!(h<l))return A.a(m,h)
m[h]=0}if(n>=0){j&2&&A.c(m)
if(!(n<l))return A.a(m,n)
m[n]=0}},
hW(a,b,c,d,e){var s=this.p2
if(s<d)s=d
while(s<c)s+=this.eJ(a,b,s,c,d,e)
this.p2=c},
eJ(a8,a9,b0,b1,b2,b3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=this,a6=A.D(a9,b0,a5.f,a5.e),a7=a5.b
if(!(a6<a7.length))return A.a(a7,a6)
s=a7[a6]
r=b0+2
a7.$flags&2&&A.c(a7)
a7[a6]=r
a7=a5.as
q=(r&a7)<<1>>>0
p=q+1
o=a5.a5(b1,b2,B.a.B(1,a5.a.b))
n=b0>a7?b0-a7:0
m=n>b2?n:b2
l=b0+9
k=a5.d
r=a5.c
j=r.length
i=r.$flags|0
h=a8.length
g=q
f=0
e=0
d=8
for(;;){if(!(k>0&&s!==0))break
c=s-2
if(c<o)break;--k
b=(s&a7)<<1>>>0
a=f<e?f:e
a+=a5.a0(a8,a9,b0+a,c+a,b3)
if(a>d){a0=c+a
if(a0>l)l=a0
d=a}a1=b0+a
if(a1===b3)break
a2=c+a
if(!(a2>=0&&a2<h))return A.a(a8,a2)
a2=a8[a2]
if(!(a1>=0&&a1<h))return A.a(a8,a1)
if(a2<a8[a1]){i&2&&A.c(r)
if(!(g>=0&&g<j))return A.a(r,g)
r[g]=s
if(c<=m){g=-1
break}g=b+1
if(!(g<j))return A.a(r,g)
s=r[g]
f=a}else{i&2&&A.c(r)
if(!(p>=0&&p<j))return A.a(r,p)
r[p]=s
if(c<=m){p=-1
break}if(!(b<j))return A.a(r,b)
s=r[b]
e=a
p=b}}if(g>=0){i&2&&A.c(r)
if(!(g<j))return A.a(r,g)
r[g]=0}if(p>=0){i&2&&A.c(r)
if(!(p<j))return A.a(r,p)
r[p]=0}a3=l-(b0+8)
if(d>384){a4=d-384
a4=a4<192?a4:192
if(a4>a3)a3=a4}return a3},
ea(b9,c0,c1,c2,c3,c4,c5,c6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8=this
if(c1<b8.p2)return 0
b8.hW(b9,c0,c1,c2,c3)
s=b8.ax
r=s-1
q=b8.a5(c1,c2,B.a.B(1,b8.a.b))
p=c5?4:3
o=c5?1:0
n=c1+s
m=s===3
l=b8.dy
k=l.$flags|0
j=b8.fr
i=j.$flags|0
h=0
for(;o<p;++o){if(o===3)g=c4[0]-1
else{if(!(o<3))return A.a(c4,o)
g=c4[o]}f=c1-g
e=!0
if(g>0)if(f>=q){e=b8.p4
if(f<e)e=f>e-4
else e=!1}if(e)continue
d=m?16777215:4294967295
if((c0.getUint32(f,!0)&d)>>>0!==(c0.getUint32(c1,!0)&d)>>>0)continue
c=s+b8.a0(b9,c0,n,f+s,c3)
if(c>r){e=c5?1:0
i&2&&A.c(j)
if(!(h<4096))return A.a(j,h)
j[h]=o-e+1
k&2&&A.c(l)
l[h]=c;++h
if(c>c6||c1+c>=c3)return h
r=c}}if(m&&r<3){f=b8.CW
if(f<c2)f=c2
for(n=b8.ch,m=32-b8.ay,e=n.$flags|0;f<c1;){b=B.a.aj(A.vt(c0.getUint32(f,!0)<<8>>>0,506832829),m);++f
e&2&&A.c(n)
if(!(b<n.length))return A.a(n,b)
n[b]=f}b8.CW=c1
m=b8.iI(c0,c1)
if(!(m<n.length))return A.a(n,m)
a=n[m]
a0=a-1
if(a!==0&&a0>=q&&c1-a0<262144){c=b8.a0(b9,c0,c1,a0,c3)
if(c>=3){i&2&&A.c(j)
j[0]=c1-a0+3
k&2&&A.c(l)
l[0]=c
if(c>c6||c1+c>=c3){b8.p2=c1+1
return 1}r=c
h=1}}}a1=A.D(c0,c1,b8.f,b8.e)
n=b8.b
if(!(a1<n.length))return A.a(n,a1)
a=n[a1]
m=c1+2
n.$flags&2&&A.c(n)
n[a1]=m
n=b8.as
a2=(m&n)<<1>>>0
a3=a2+1
a4=c1+9
a5=c1>n?c1-n:0
a6=a5>c2?a5:c2
a7=b8.d
m=b8.c
e=m.length
b=m.$flags|0
a8=b9.length
a9=a2
b0=0
b1=0
for(;;){b2=a7-1
if(!(a7>0&&a!==0))break
a0=a-2
if(a0<q)break
b3=(a&n)<<1>>>0
c=b0<b1?b0:b1
c+=b8.a0(b9,c0,c1+c,a0+c,c3)
if(c>r){b4=a0+c
if(b4>a4)a4=b4
i&2&&A.c(j)
if(!(h<4096))return A.a(j,h)
j[h]=c1-a0+3
k&2&&A.c(l)
l[h]=c;++h
if(c>4096||c1+c>=c3)break
r=c}b5=a0+c
if(!(b5>=0&&b5<a8))return A.a(b9,b5)
b5=b9[b5]
b6=c1+c
if(!(b6>=0&&b6<a8))return A.a(b9,b6)
if(b5<b9[b6]){b&2&&A.c(m)
if(!(a9>=0&&a9<e))return A.a(m,a9)
m[a9]=a
if(a0<=a6){a9=-1
break}a9=b3+1
if(!(a9<e))return A.a(m,a9)
a=m[a9]
b0=c}else{b&2&&A.c(m)
if(!(a3>=0&&a3<e))return A.a(m,a3)
m[a3]=a
if(a0<=a6){a3=-1
break}if(!(b3<e))return A.a(m,b3)
a=m[b3]
b1=c
a3=b3}a7=b2}if(a9>=0){b&2&&A.c(m)
if(!(a9<e))return A.a(m,a9)
m[a9]=0}if(a3>=0){b&2&&A.c(m)
if(!(a3<e))return A.a(m,a3)
m[a3]=0}b7=a4-8
n=c1+1
b8.p2=b7>n?b7:n
return h},
dd(a,b,c,d){var s,r,q,p,o,n=a*3,m=b*3
if(c>3){s=this.k3
r=m+2
q=n+1
if(!(q>=0&&q<12297))return A.a(s,q)
q=s[q]
s.$flags&2&&A.c(s)
if(!(r<12297))return A.a(s,r)
s[r]=q
q=m+1
if(!(n>=0&&n<12297))return A.a(s,n)
r=s[n]
if(!(q<12297))return A.a(s,q)
s[q]=r
if(!(m<12297))return A.a(s,m)
s[m]=c-3
return}s=d?1:0
p=c-1+s
if(p===0){s=this.k3
if(!(n>=0&&n<12297))return A.a(s,n)
r=s[n]
s.$flags&2&&A.c(s)
if(!(m<12297))return A.a(s,m)
s[m]=r
r=m+1
q=n+1
if(!(q<12297))return A.a(s,q)
q=s[q]
if(!(r<12297))return A.a(s,r)
s[r]=q
q=m+2
r=n+2
if(!(r<12297))return A.a(s,r)
r=s[r]
if(!(q<12297))return A.a(s,q)
s[q]=r
return}s=this.k3
if(p===3){if(!(n>=0&&n<12297))return A.a(s,n)
o=s[n]-1}else{r=n+p
if(!(r>=0&&r<12297))return A.a(s,r)
o=s[r]}r=m+2
if(p>=2){q=n+1
if(!(q>=0&&q<12297))return A.a(s,q)
q=s[q]}else{q=n+2
if(!(q>=0&&q<12297))return A.a(s,q)
q=s[q]}s.$flags&2&&A.c(s)
if(!(r<12297))return A.a(s,r)
s[r]=q
q=m+1
if(!(n>=0&&n<12297))return A.a(s,n)
r=s[n]
if(!(q<12297))return A.a(s,q)
s[q]=r
if(!(m<12297))return A.a(s,m)
s[m]=o},
eP(e2,e3,e4,e5,e6,e7,e8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,d0,d1,d2,d3,d4,d5,d6,d7=this,d8=e5-8,d9=d7.k4,e0=d7.a,e1=e0.r
d9.ch=e1>2?2:e1
d9.jL(e2,e4,e5)
e1=d7.ok
s=d7.p1
e1.a=s
r=s==null
q=r?null:s.e
e1.b=q==null?0:q
q=r?null:s.f
e1.c=q==null?0:q
e1.f=e1.e=e1.d=0
if(!r)e1.fa(s,0,e5-e4)
p=e0.f
p=p<4095?p:4095
e0=d7.p4
o=e4===(e6>e0?e6:e0)?e4+1:e4
e0=d7.p2
d7.CW=e0<e6?d7.p2=e6:e0
for(e0=d7.k1,s=d7.id,r=d7.k2,q=s.$flags|0,n=r.$flags|0,m=e0.$flags|0,l=d7.k3,k=d7.go,j=k.$flags|0,i=l.$flags|0,h=d7.dy,g=d7.fr,f=d7.ax,e=d7.fy,d=e.$flags|0,c=e4;o<d8;){b=o-c
a=e1.fH(h,g,d7.ea(e2,e3,o,e6,e5,e8,b===0,p),o-e4,e5-o,f)
if(a===0){++o
continue}q&2&&A.c(s)
s[0]=0
m&2&&A.c(e0)
e0[0]=b
a0=d9.aB(b)
j&2&&A.c(k)
k[0]=a0
a0=e8[0]
i&2&&A.c(l)
l[0]=a0
l[1]=e8[1]
l[2]=e8[2]
a0=a-1
if(!(a0>=0&&a0<4096))return A.a(h,a0)
a1=h[a0]
a2=a1>p
if(a2){a3=g[a0]
a4=a1
a5=a4}else{a5=0
a4=0
a3=0}a6=0
if(!a2){for(a7=1;a7<f;++a7){if(!(a7<4099))return A.a(k,a7)
k[a7]=1073741824
s[a7]=0
e0[a7]=b+a7}for(a8=0;a8<a;++a8){if(!(a8<4096))return A.a(g,a8)
a9=g[a8]
b0=h[a8]
if(d9.ch===0)for(;a7<=b0;++a7){if(!(a7>=0&&a7<4099))return A.a(s,a7)
s[a7]=a7
n&2&&A.c(r)
r[a7]=a9
e0[a7]=0
k[a7]=k[0]+d9.fF(a9,a7)+d9.aB(0)}else{b1=d9.fE(a9)
for(;a7<=b0;++a7){if(!(a7>=0&&a7<4099))return A.a(s,a7)
s[a7]=a7
n&2&&A.c(r)
r[a7]=a9
e0[a7]=0
k[a7]=k[0]+b1+d9.fD(a7)+d9.aB(0)}}}a5=a7-1
if(!(a7>=0&&a7<4099))return A.a(k,a7)
k[a7]=1073741824
for(b2=1;a2=!1,b2<=a5;++b2){b3=o+b2
a0=b2-1
if(!(a0<4099))return A.a(e0,a0)
b4=e0[a0]+1
b5=k[a0]+d9.dL(e2,b3-1,1)+d9.aB(b4)-d9.aB(b4-1)
if(!(b2<4099))return A.a(k,b2)
b6=k[b2]
if(b5<=b6){b7=s[b2]
b8=r[b2]
b9=e0[b2]
k[b2]=b5
s[b2]=s[a0]
c0=r[a0]
n&2&&A.c(r)
r[b2]=c0
e0[b2]=b4
c1=a0*3
c2=b2*3
if(!(c1<12297))return A.a(l,c1)
a0=l[c1]
if(!(c2<12297))return A.a(l,c2)
l[c2]=a0
a0=c2+1
c0=c1+1
if(!(c0<12297))return A.a(l,c0)
c0=l[c0]
if(!(a0<12297))return A.a(l,a0)
l[a0]=c0
c0=c2+2
a0=c1+2
if(!(a0<12297))return A.a(l,a0)
a0=l[a0]
if(!(c0<12297))return A.a(l,c0)
l[c0]=a0
c3=d9.aB(1)-d9.aB(0)
if(d9.ch>=1&&b9===0&&c3<0&&b3<e5){c4=b6+d9.dL(e2,b3,1)+c3
if(c4<b5+d9.dL(e2,b3,1)+d9.aB(b4+1)-d9.aB(b4)){a0=b2+1
if(!(a0<4099))return A.a(k,a0)
a0=c4<k[a0]}else a0=!1
if(a0){c5=b2-b7
a0=b2+1
if(!(a0<4099))return A.a(s,a0)
s[a0]=b7
r[a0]=b8
if(!(c5>=0&&c5<4099))return A.a(e0,c5)
d7.dd(c5,a0,b8,e0[c5]===0)
e0[a0]=1
k[a0]=c4
if(a5<a0)a5=a0}}}if(e0[b2]===0){a0=b2-s[b2]
b6=r[b2]
if(!(a0>=0&&a0<4099))return A.a(e0,a0)
d7.dd(a0,b2,b6,e0[a0]===0)}if(b3>d8)continue
if(b2===a5)break
if(d9.ch===0){a0=b2+1
if(!(a0<4099))return A.a(k,a0)
a0=k[a0]<=k[b2]+128}else a0=!1
if(a0)continue
c6=k[b2]+d9.aB(0)
c7=b2*3
if(!(c7<12297))return A.a(l,c7)
a0=l[c7]
d&2&&A.c(e)
e[0]=a0
a0=c7+1
if(!(a0<12297))return A.a(l,a0)
e[1]=l[a0]
a0=c7+2
if(!(a0<12297))return A.a(l,a0)
e[2]=l[a0]
a=e1.fH(h,g,d7.ea(e2,e3,b3,e6,e5,e,e0[b2]===0,p),b3-e4,e5-b3,f)
if(a===0)continue
a0=a-1
if(!(a0>=0&&a0<4096))return A.a(h,a0)
c8=h[a0]
if(c8>p||b2+c8>=4096||b3+c8>=e5){a3=g[a0]
a5=b2+c8
a4=c8
a2=!0
break}for(a8=0;a8<a;++a8){if(!(a8<4096))return A.a(g,a8)
a9=g[a8]
b0=h[a8]
c9=a8>0?h[a8-1]+1:f
if(d9.ch===0)for(d0=b0;d0>=c9;--d0){a7=b2+d0
d1=c6+d9.fF(a9,d0)
if(a7<=a5){if(!(a7>=0&&a7<4099))return A.a(k,a7)
a0=d1<k[a7]}else a0=!0
if(a0){while(a5<a7){++a5
if(!(a5>=0&&a5<4099))return A.a(k,a5)
k[a5]=1073741824
e0[a5]=1}if(!(a7>=0&&a7<4099))return A.a(s,a7)
s[a7]=d0
n&2&&A.c(r)
r[a7]=a9
e0[a7]=0
k[a7]=d1}else break}else for(a0=c6+d9.fE(a9),d0=b0;d0>=c9;--d0){a7=b2+d0
d1=a0+d9.fD(d0)
if(a7<=a5){if(!(a7>=0&&a7<4099))return A.a(k,a7)
b6=d1<k[a7]}else b6=!0
if(b6){while(a5<a7){++a5
if(!(a5>=0&&a5<4099))return A.a(k,a5)
k[a5]=1073741824
e0[a5]=1}if(!(a7>=0&&a7<4099))return A.a(s,a7)
s[a7]=d0
n&2&&A.c(r)
r[a7]=a9
e0[a7]=0
k[a7]=d1}}}a0=a5+1
if(!(a0>=0&&a0<4099))return A.a(k,a0)
k[a0]=1073741824}if(!a2){if(!(a5>=0&&a5<4099))return A.a(s,a5)
a4=s[a5]
a6=e0[a5]
a3=r[a5]
b2=a5-a4}}else b2=0
if(a4===0){o+=a5
continue}if(a6===0){if(!(b2>=0&&b2<4099))return A.a(e0,b2)
d7.dd(b2,4098,a3,e0[b2]===0)
a0=l[12294]
e8.$flags&2&&A.c(e8)
if(0>=3)return A.a(e8,0)
e8[0]=a0
a0=l[12295]
if(1>=3)return A.a(e8,1)
e8[1]=a0
a0=l[12296]
if(2>=3)return A.a(e8,2)
e8[2]=a0}else{a0=a5*3
if(!(a0>=0&&a0<12297))return A.a(l,a0)
b6=l[a0]
e8.$flags&2&&A.c(e8)
if(0>=3)return A.a(e8,0)
e8[0]=b6
b6=a0+1
if(!(b6<12297))return A.a(l,b6)
b6=l[b6]
if(1>=3)return A.a(e8,1)
e8[1]=b6
a0+=2
if(!(a0<12297))return A.a(l,a0)
a0=l[a0]
if(2>=3)return A.a(e8,2)
e8[2]=a0
b2-=a6}d2=b2+2
if(!(d2>=0&&d2<4099))return A.a(s,d2)
s[d2]=a4
n&2&&A.c(r)
r[d2]=a3
e0[d2]=a6
for(d3=b2,d4=d2;;){if(!(d3>=0&&d3<4099))return A.a(s,d3)
d0=s[d3]
d5=e0[d3]
d6=r[d3]
if(!(d4>=0))return A.a(e0,d4)
e0[d4]=d5
if(d0===0)break;--d4
if(!(d4>=0))return A.a(s,d4)
s[d4]=d0
r[d4]=d6
e0[d4]=d5
d3-=d5+d0}for(c7=d4;c7<=d2;++c7){if(!(c7>=0))return A.a(e0,c7)
d5=e0[c7]
d0=s[c7]
a9=r[c7]
if(d0===0){o=c+d5
continue}d9.jK(e2,c,d5,a9,d0)
e7.ad(0,e2,c,d5,a9,d0-3)
c+=d5+d0
o=c}d9.cH()}e7.bv(e2,c,e5)},
i7(a,b){var s=this,r=s.p2
if(s.rx||r===b){s.p2=b
return}if(b-r>384){s.d1(a,r,r+96)
r=b-32}s.d1(a,r,b)
s.p2=b},
eI(a,b,c){var s,r,q,p=this,o=B.a.B(a,p.r),n=p.db,m=p.dx,l=(o^m)>>>0,k=n.length
if(!(l<k))return A.a(n,l)
s=p.x
r=(n[l]-1&s)>>>0
s=r===0?s:r
n.$flags&2&&A.c(n)
n[l]=s
l=p.cx
q=(o|s)>>>0
l.$flags&2&&A.c(l)
if(!(q<l.length))return A.a(l,q)
l[q]=c+1
m=(q^m)>>>0
if(!(m<k))return A.a(n,m)
n[m]=b},
d1(a,b,c){var s,r,q,p
for(s=this.Q,r=this.f,q=b;q<c;){p=A.D(a,q,r,s)
this.eI(p>>>8,p&255,q);++q}},
b1(a,b,c,d,e){return A.mJ(a,b,c,d,e)},
a0(a,b,c,d,e){return A.mJ(a,b,c,d,e)},
iI(a,b){var s=a.getUint32(b,!0)<<8,r=s&65535
return B.a.aj(r*42941+((s>>>16)*42941+r*7733&65535)*65536>>>0,32-this.ay)}}
A.jm.prototype={
aa(a){var s=a+1,r=B.a.gC(s)-1
if(this.ch===0)return r<<8>>>0
return(r<<8>>>0)+B.a.b3(s<<8>>>0,r)},
jL(a,b,c){var s,r,q,p,o,n,m,l=this
l.CW=!1
if(l.f===0){if(c-b<=8)l.CW=!0
s=l.cx
if(s!=null){l.iF(s)
l.eW()
l.cH()
return}r=l.a
B.j.O(r,0,256,0)
for(q=a.length,p=r.$flags|0,o=b;o<c;++o){if(!(o>=0&&o<q))return A.a(a,o)
n=a[o]
if(!(n<256))return A.a(r,n)
m=r[n]
p&2&&A.c(r)
r[n]=m+1}l.e=l.ex(r,8,!1)
r=l.b
B.j.O(r,0,36,1)
r.$flags&2&&A.c(r)
r[0]=4
r[1]=2
l.f=A.m4(r)
B.j.O(l.c,0,53,1)
l.r=53
r=l.d
B.j.O(r,0,32,1)
for(q=r.$flags|0,o=0;o<11;++o){p=B.er[o]
q&2&&A.c(r)
r[o]=p}l.w=A.m4(r)}else{l.e=l.c6(l.a,12)
l.f=l.c6(l.b,11)
l.r=l.c6(l.c,11)
l.w=l.c6(l.d,11)}l.eW()
l.cH()},
iF(a){var s,r,q,p,o,n,m,l=this
l.CW=!1
l.e=0
for(s=l.a,r=s.$flags|0,q=a.b,p=0,o=0;p<256;++p){n=p>a.r?0:q[p]
m=n!==0?B.a.m(1,11-n):1
r&2&&A.c(s)
s[p]=m
o+=m
l.e=o}l.f=A.m3(l.b,l.cy,36)
l.r=A.m3(l.c,l.dx,53)
l.w=A.m3(l.d,l.db,32)},
eW(){var s,r,q,p,o,n=this
for(s=n.x,r=n.a,q=s.$flags|0,p=0;p<256;++p){o=n.aa(r[p])
q&2&&A.c(s)
s[p]=o}for(s=n.y,r=n.b,q=s.$flags|0,p=0;p<36;++p){o=n.aa(r[p])
q&2&&A.c(s)
s[p]=o}for(s=n.z,r=n.c,q=s.$flags|0,p=0;p<53;++p){o=n.aa(r[p])
q&2&&A.c(s)
s[p]=o}for(s=n.Q,r=n.d,q=s.$flags|0,p=0;p<32;++p){o=n.aa(r[p])
q&2&&A.c(s)
s[p]=o}},
cH(){var s=this
s.as=s.aa(s.e)
s.at=s.aa(s.f)
s.ax=s.aa(s.r)
s.ay=s.aa(s.w)},
ex(a,b,c){var s,r,q,p,o,n
for(s=a.length,r=a.$flags|0,q=0,p=0;p<s;++p){if(c)o=1
else o=a[p]>0?1:0
n=o+B.a.b3(a[p],b)
r&2&&A.c(a)
a[p]=n
q+=n}return q},
c6(a,b){var s=A.m4(a),r=B.a.bb(s,b)
if(r<=1)return s
return this.ex(a,B.a.gC(r)-1,!0)},
dL(a,b,c){var s,r,q,p,o,n,m
if(c===0)return 0
if(this.CW)return c*6*256
s=this.as
r=s*c
q=s-256
for(s=this.x,p=a.length,o=0;o<c;++o){n=b+o
if(!(n>=0&&n<p))return A.a(a,n)
n=a[n]
if(!(n<256))return A.a(s,n)
m=s[n]
r-=m>q?q:m}return r},
aB(a){var s,r,q,p,o=this
if(o.CW)return o.aa(a)
if(a===131072)return 256+o.aB(131071)
s=A.p2(a)
r=$.hE()
if(!(s>=0&&s<r.length))return A.a(r,s)
r=r[s]
q=o.at
p=o.y
if(!(s<36))return A.a(p,s)
return(r<<8>>>0)+q-p[s]},
fF(a,b){var s,r,q,p,o,n=this,m=B.a.gC(a)-1,l=b-3
if(n.CW)return n.aa(l)+(16+m<<8>>>0)
s=n.ay
r=n.Q
if(!(m>=0&&m<32))return A.a(r,m)
q=(m<<8>>>0)+(s-r[m])
if(n.ch<2&&m>=20)q+=(m-19)*2*256
p=A.mF(l)
s=$.eO()
if(!(p>=0&&p<s.length))return A.a(s,p)
s=s[p]
r=n.ax
o=n.z
if(!(p<53))return A.a(o,p)
return q+((s<<8>>>0)+(r-o[p]))+51},
fE(a){var s,r,q,p=this,o=B.a.gC(a)-1
if(p.CW)return 16+o<<8>>>0
s=p.ay
r=p.Q
if(!(o>=0&&o<32))return A.a(r,o)
q=(o<<8>>>0)+(s-r[o])
return(p.ch<2&&o>=20?q+(o-19)*2*256:q)+51},
fD(a){var s,r,q,p,o=this,n=a-3
if(o.CW)return o.aa(n)
s=A.mF(n)
r=$.eO()
if(!(s>=0&&s<r.length))return A.a(r,s)
r=r[s]
q=o.ax
p=o.z
if(!(s<53))return A.a(p,s)
return(r<<8>>>0)+(q-p[s])},
jK(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
for(s=a.length,r=g.a,q=r.$flags|0,p=g.x,o=p.$flags|0,n=0;n<c;++n){m=b+n
if(!(m>=0&&m<s))return A.a(a,m)
l=a[m]
if(!(l<256))return A.a(r,l)
k=r[l]+2
q&2&&A.c(r)
r[l]=k
m=g.aa(k)
o&2&&A.c(p)
p[l]=m}g.e=g.e+c*2
j=A.p2(c)
s=g.y
r=g.b
if(!(j>=0&&j<36))return A.a(r,j)
q=r[j]+1
r.$flags&2&&A.c(r)
r[j]=q
q=g.aa(q)
s.$flags&2&&A.c(s)
s[j]=q;++g.f
i=B.a.gC(d)-1
q=g.Q
s=g.d
if(!(i>=0&&i<32))return A.a(s,i)
r=s[i]+1
s.$flags&2&&A.c(s)
s[i]=r
r=g.aa(r)
q.$flags&2&&A.c(q)
q[i]=r;++g.w
h=A.mF(e-3)
r=g.z
q=g.c
if(!(h>=0&&h<53))return A.a(q,h)
s=q[h]+1
q.$flags&2&&A.c(q)
q[h]=s
s=g.aa(s)
r.$flags&2&&A.c(r)
r[h]=s;++g.r}}
A.jn.prototype={
ja(a,b,c,d){var s,r,q,p=this
p.b=0
s=b.r
if(s<=4)return 0
p.c=a
p.d=b
p.e=c
p.f=d
p.dl(0,s)
r=p.a
q=p.b
r.$flags&2&&A.c(r)
if(!(q<198))return A.a(r,q)
r[q]=s
return q},
dl(a,b){var s,r,q,p,o=this
if(b-a<300||o.b>=196)return
s=B.a.q(a+b,2)
r=o.d0(a,b)
if(o.d0(a,s)+o.d0(s,b)<r){o.dl(a,s)
q=o.a
p=o.b++
q.$flags&2&&A.c(q)
if(!(p<198))return A.a(q,p)
q[p]=s
o.dl(s,b)}},
d0(a,b){var s,r,q,p=this,o=p.d
o===$&&A.e()
s=o.cs(0,a)
o=p.d
r=b===o.r?o.e:s+o.cs(a,b)
o=p.e
o===$&&A.e()
q=p.c
q===$&&A.e()
q=o.dG(q,p.d.a,s,r)
o=p.f
o===$&&A.e()
return q+o.dG(p.c,p.d,a,b)+3}}
A.js.prototype={
l(a){return"ZstdSequencesException: "+this.a}}
A.jp.prototype={
gjB(){var s=this.r
if(s===$)s=this.r=new Uint8Array(8)
return s},
dM(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this
for(s=a.w,r=a.x,q=a.y,p=f.a,o=p.$flags|0,n=f.b,m=n.$flags|0,l=f.c,k=l.$flags|0,j=0;j<3;++j){i=B.L[j]
if(!(j<s.length))return A.a(s,j)
h=s[j]
if(!(j<r.length))return A.a(r,j)
g=r[j]
if(!(j<q.length))return A.a(q,j)
f.dw(i,j,h,g,q[j])
g=B.L[j]
o&2&&A.c(p)
p[j]=g
if(!(j<q.length))return A.a(q,j)
g=q[j]
m&2&&A.c(n)
n[j]=g
k&2&&A.c(l)
l[j]=2}},
j4(a,b,c,a0,a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this
if(b>=c)A.u9()
s=b
m=B.d.t(a,s)
r=null
if(m<128){r=m
l=s
if(typeof l!=="number")return l.v()
s=l+1}else if(m<255){l=s
if(typeof l!=="number")return l.v()
if(l+2>c)A.oB()
l=s
if(typeof l!=="number")return l.v();++l
if(l>>>0!==l||l>=a.length)return A.a(a,l)
r=(m-128<<8>>>0)+a[l]
l=s
if(typeof l!=="number")return l.v()
s=l+2}else{l=s
if(typeof l!=="number")return l.v()
if(l+3>c)A.oB()
l=s
if(typeof l!=="number")return l.v();++l
k=a.length
if(l>>>0!==l||l>=k)return A.a(a,l)
l=a[l]
j=s
if(typeof j!=="number")return j.v()
j+=2
if(j>>>0!==j||j>=k)return A.a(a,j)
r=l+(a[j]<<8>>>0)+32512
j=s
if(typeof j!=="number")return j.v()
s=j+3}if(J.L(r,0)){if(!J.L(s,c))A.t0()
i=a0.c
if(i>a3)A.rI()
s=a1.e
l=a1.c
k=s+i
B.d.F(l,s,k,l,s+a3+64)
a1.e=k
return}l=s
if(typeof l!=="number")return l.aG()
if(l>=c)A.rT()
h=B.d.t(a,s)
l=s
if(typeof l!=="number")return l.v()
s=l+1
if((h&3)!==0)A.tX()
l=s
k=d.di(a,s,c,0,h>>>6&3)
if(typeof l!=="number")return l.v()
s=l+k
k=s
l=d.di(a,s,c,1,h>>>4&3)
if(typeof k!=="number")return k.v()
s=k+l
l=s
k=d.di(a,s,c,2,h>>>2&3)
if(typeof l!=="number")return l.v()
s=l+k
k=s
if(typeof k!=="number")return A.b_(k)
q=c-k
l=q
if(typeof l!=="number")return l.cG()
if(l<=0)A.u8()
p=null
o=4
try{l=q
k=o
if(typeof l!=="number")return l.aG()
if(typeof k!=="number")return A.b_(k)
if(l>=k)p=d.fL(a,A.k(a,0,null),s,q,a0,a1,a2,r,a3)
else{l=d.gjB()
B.d.O(l,0,o,0)
k=o
j=q
if(typeof k!=="number")return k.v()
if(typeof j!=="number")return A.b_(j)
B.d.F(l,o,k+j,a,s)
g=d.w
if(g===$){f=A.k(l,0,null)
d.w!==$&&A.oZ()
d.w=f
g=f}p=d.fL(l,g,o,q,a0,a1,a2,r,a3)}}catch(e){l=A.a3(e)
if(t.G.b(l)){n=l
A.tF(n)}else throw e}a1.sjE(p)},
di(a,b,c,d,e){var s,r,q,p,o,n=this
if(!(d<3))return A.a(B.L,d)
s=B.L[d]
switch(e){case 0:r=n.a
q=B.dg[d]
r.$flags&2&&A.c(r)
r[d]=q
q=n.b
r=B.dJ[d]
q.$flags&2&&A.c(q)
q[d]=r
r=n.c
r.$flags&2&&A.c(r)
r[d]=1
return 0
case 1:if(b>=c)A.u1()
if(!(b>=0&&b<a.length))return A.a(a,b)
p=a[b]
if(p>B.ap[d])A.u0(p)
r=n.x
r.$flags&2&&A.c(r)
if(!(s<1440))return A.a(r,s)
r[s]=s
r=n.y
r.$flags&2&&A.c(r)
r[s]=0
r=n.z
q=$.n3()[d]
if(!(p<q.length))return A.a(q,p)
q=q[p]
r.$flags&2&&A.c(r)
r[s]=q
q=n.Q
r=$.n2()[d]
if(!(p<r.length))return A.a(r,p)
r=r[p]
q.$flags&2&&A.c(q)
q[s]=r
r=n.a
r.$flags&2&&A.c(r)
r[d]=s
r=n.b
r.$flags&2&&A.c(r)
r[d]=0
r=n.c
r.$flags&2&&A.c(r)
r[d]=2
return 1
case 2:r=n.d
o=A.oX(a,b,c,r,B.ap[d],B.dQ[d])
q=o.c
n.dw(s,d,r,o.b,q)
r=n.a
r.$flags&2&&A.c(r)
r[d]=s
r=n.b
r.$flags&2&&A.c(r)
r[d]=q
q=n.c
q.$flags&2&&A.c(q)
q[d]=2
return o.d
default:if(n.c[d]===0)A.tU()
return 0}}}
A.jr.prototype={
l(a){return"ZstdSequencesEncoderException: "+this.a}}
A.jo.prototype={
ad(a,b,c,d,e,f){var s,r,q,p,o,n=this
if(d>0){s=n.e
B.d.F(n.a,s,s+d,b,c)
n.e+=d}s=n.r
r=s<<2>>>0
q=n.f
q.$flags&2&&A.c(q)
p=q.length
if(!(r<p))return A.a(q,r)
q[r]=d
o=r+1
if(!(o<p))return A.a(q,o)
q[o]=f
o=r+2
if(!(o<p))return A.a(q,o)
q[o]=e
n.r=s+1},
cs(a,b){var s,r,q,p,o
for(s=a*4,r=b*4,q=this.f,p=q.length,o=0;s<r;s+=4){if(!(s<p))return A.a(q,s)
o+=q[s]}return o},
jz(a,b){var s,r,q,p,o,n
for(s=a*4,r=b*4,q=this.f,p=q.length,o=0;s<r;s+=4){n=s+1
if(!(n<p))return A.a(q,n)
o+=q[n]+3}return o},
bv(a,b,c){var s,r=c-b
if(r>0){s=this.e
B.d.F(this.a,s,s+r,a,b)
this.e+=r}}}
A.ey.prototype={
aA(){var s,r=this
if(r.r){s=r.a
r.a=r.b
r.b=s}r.c=r.d
r.e=r.f}}
A.jq.prototype={
je(a,b,c,d,e){var s,r,q,p,o,n,m=this,l=e-d
m.eF()
if(l<128){s=b+1
a.$flags&2&&A.c(a)
if(!(b>=0&&b<a.length))return A.a(a,b)
a[b]=l}else{s=b+1
r=a.$flags|0
q=s+1
if(l<32512){p=B.a.n(l,8)
r&2&&A.c(a)
r=a.length
if(!(b>=0&&b<r))return A.a(a,b)
a[b]=p+128
if(!(s>=0&&s<r))return A.a(a,s)
a[s]=l&255
s=q}else{r&2&&A.c(a)
r=a.length
if(!(b>=0&&b<r))return A.a(a,b)
a[b]=255
p=l-32512
if(!(s>=0&&s<r))return A.a(a,s)
a[s]=p&255
s=q+1
p=B.a.n(p,8)
if(!(q>=0&&q<r))return A.a(a,q)
a[q]=p}}if(l===0)return s-b
m.en(c,d,e)
q=s+1
r=m.es(a,q,c,l,e)
p=m.as
o=m.at
n=m.ax
a.$flags&2&&A.c(a)
if(!(s>=0&&s<a.length))return A.a(a,s)
a[s]=(p<<6|o<<4|n<<2)>>>0
return m.iR(a,q+r,c,d,e)-b},
dG(a,b,c,d){var s=this,r=d-c,q=r>=128?1:0,p=r>=32512?1:0,o=2+q+p
if(r===0)return o
s.eF()
s.en(b,c,d)
return o+s.es(a,0,b,r,d)+A.m5(s.as,s.a,35,s.x,$.lA(),6,$.hE(),r)+A.m5(s.at,s.b,31,s.y,$.lC(),5,null,r)+A.m5(s.ax,s.c,52,s.z,$.lB(),6,$.eO(),r)},
eF(){var s,r,q,p
for(s=[this.x,this.y,this.z],r=s.length,q=0;q<r;++q){p=s[q]
p.r=!1
p.d=p.c
p.f=p.e}},
en(a7,a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=this.a
B.j.O(a6,0,64,0)
s=this.b
B.j.O(s,0,32,0)
r=this.c
B.j.O(r,0,64,0)
q=$.n0()
p=$.n1()
o=$.hE()
n=$.eO()
m=a7.f
l=a9*4
for(k=a8*4,j=m.length,i=o.length,h=n.length,g=a6.$flags|0,f=s.$flags|0,e=r.$flags|0,d=q.length,c=p.length;k<l;k+=4){if(!(k<j))return A.a(m,k)
b=m[k]
if(b<64){if(!(b>=0&&b<d))return A.a(q,b)
a=q[b]}else a=A.ds(b)+19
a0=k+1
if(!(a0<j))return A.a(m,a0)
a1=m[a0]
if(a1<128){if(!(a1>=0&&a1<c))return A.a(p,a1)
a2=p[a1]}else a2=A.ds(a1)+36
a0=k+2
if(!(a0<j))return A.a(m,a0)
a3=A.ds(m[a0])
a0=k+3
if(!(a>=0&&a<i))return A.a(o,a)
a4=o[a]
if(!(a2>=0&&a2<h))return A.a(n,a2)
a5=n[a2]
m.$flags&2&&A.c(m)
if(!(a0<j))return A.a(m,a0)
m[a0]=(a|a2<<6|a3<<12|a4<<18|a5<<23)>>>0
a5=a&63
a4=a6[a5]
g&2&&A.c(a6)
a6[a5]=a4+1
a4=a3&31
a5=s[a4]
f&2&&A.c(s)
s[a4]=a5+1
a5=a2&63
a4=r[a5]
e&2&&A.c(r)
r[a5]=a4+1}},
es(a,b,c,d,e){var s,r,q,p,o,n=this,m=c.f,l=(e-1<<2>>>0)+3
if(!(l<m.length))return A.a(m,l)
s=m[l]
r=n.ds(a,b,n.a,d,35,9,$.lA(),6,n.x,s&63)
q=b+r.b
p=n.ds(a,q,n.b,d,31,8,$.lC(),5,n.y,B.a.n(s,12)&63)
q+=p.b
o=n.ds(a,q,n.c,d,52,9,$.lB(),6,n.z,B.a.n(s,6)&63)
n.as=r.a
n.at=p.a
n.ax=o.a
return q+o.b-b},
ds(a,b,a0,a1,a2,a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=1099511627776
a6.f=a6.d=a6.r=!1
for(s=a0.length,r=0,q=0,p=0,o=0;o<=a2;++o){if(!(o<s))return A.a(a0,o)
n=a0[o]
if(n===0)continue
if(n>q){q=n
r=o}p=o}m=a4.length-1
l=p<=m
if(q===a1){if(l&&a1<=2)return d.dn(a4,m,a5,a6)
a.$flags&2&&A.c(a)
if(!(b>=0&&b<a.length))return A.a(a,b)
a[b]=r
d.hr(a6.b,r)
a6.r=!0
return B.eJ}s=d.Q
if(s<3){if(l&&a6.e&&a1<1000){a6.f=a6.d=!0
return B.aC}k=B.a.n(B.a.B(1,a5)*(9-s),3)
if(l)s=a1<k||q<B.a.ar(a1,a5-1)
else s=!1
if(s)return d.dn(a4,m,a5,a6)
j=A.mH(a3,a1,p)
d.er(a0,a1,p,j,a7)
s=d.d
i=A.lw(a,b,s,p,j)
a6.b.bs(s,p,j,d.e,d.f,d.r)
a6.d=a6.r=!0
return new A.bQ(2,i)}j=A.mH(a3,a1,p)
h=l?A.nQ(a4,a5,a0,p):c
g=a6.c?A.nP(a6.a,a0,p):-1
f=g<0?c:B.a.n(g,8)
s=d.d
A.mG(s,a0,a1,p,j,a1>=2048)
e=(A.lw(d.w,0,s,p,j)<<3>>>0)+A.qR(a0,p,a1)
if(l&&h<=f&&h<=e)return d.dn(a4,m,a5,a6)
if(f<=e){a6.d=!0
a6.f=a6.e
return B.aC}d.er(a0,a1,p,j,a7)
i=A.lw(a,b,s,p,j)
a6.b.bs(s,p,j,d.e,d.f,d.r)
a6.d=a6.r=!0
return new A.bQ(2,i)},
er(a,b,c,d,e){var s,r,q
if(!(e<a.length))return A.a(a,e)
s=a[e]
if(s>1){a.$flags&2&&A.c(a)
a[e]=s-1
r=b-1}else r=b
q=A.mG(this.d,a,r,c,d,r>=2048)
a.$flags&2&&A.c(a)
a[e]=s
if(!q)throw A.b(new A.jr("One code takes every sequence",null,null))},
dn(a,b,c,d){d.b.bs(a,b,c,this.e,this.f,this.r)
d.r=!0
return B.eI},
dM(a){var s,r=this
if(!a.e)return
s=a.x
if(0>=s.length)return A.a(s,0)
r.d8(r.x,a,0,s[0])
r.d8(r.y,a,1,31)
if(2>=s.length)return A.a(s,2)
r.d8(r.z,a,2,s[2])},
d8(a,b,c,d){var s,r=a.a,q=b.w
if(!(c<q.length))return A.a(q,c)
q=q[c]
s=b.y
if(!(c<s.length))return A.a(s,c)
r.bs(q,d,s[c],this.e,this.f,this.r)
a.e=a.c=!0},
aA(){this.x.aA()
this.y.aA()
this.z.aA()},
hr(a,b){var s,r,q,p=this
for(s=p.d,r=s.$flags|0,q=0;q<=b;++q){r&2&&A.c(s)
if(!(q<53))return A.a(s,q)
s[q]=0}r&2&&A.c(s)
if(!(b<53))return A.a(s,b)
s[b]=1
a.bs(s,b,0,p.e,p.f,p.r)},
iR(a0,a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=new A.eh(A.k(a0,0,null),a1),b=this.x,a=b.r?b.b:b.a
b=this.y
s=b.r?b.b:b.a
b=this.z
r=b.r?b.b:b.a
q=a2.f
p=(a4-1)*4
b=p+3
o=q.length
if(!(b>=0&&b<o))return A.a(q,b)
n=q[b]
m=r.bd(B.a.n(n,6)&63)
b=B.a.n(n,12)&63
l=s.bd(b)
k=a.bd(n&63)
if(!(p>=0&&p<o))return A.a(q,p)
c.N(0,q[p],B.a.n(n,18)&31)
j=p+1
if(!(j<o))return A.a(q,j)
c.N(0,q[j],B.a.n(n,23)&31)
c.S()
j=p+2
if(!(j<o))return A.a(q,j)
c.N(0,q[j],b)
c.S()
i=a3*4
for(a1=p-4;a1>=i;a1-=4){b=a1+3
if(!(b<o))return A.a(q,b)
h=q[b]
g=B.a.n(h,12)&63
f=B.a.n(h,18)&31
e=B.a.n(h,23)&31
d=g+e+f
l=s.aM(c,l,g)
m=r.aM(c,m,B.a.n(h,6)&63)
k=a.aM(c,k,h&63)
if(d>=31)c.S()
if(!(a1<o))return A.a(q,a1)
c.N(0,q[a1],f)
b=a1+1
if(!(b<o))return A.a(q,b)
c.N(0,q[b],e)
if(d>56)c.S()
b=a1+2
if(!(b<o))return A.a(q,b)
c.N(0,q[b],g)
c.S()}c.N(0,m,r.c)
c.S()
c.N(0,l,s.c)
c.S()
c.N(0,k,a.c)
c.S()
return c.a1()}}
A.fY.prototype={
ew(a,b,c,d){var s
this.c=B.a.V(a,d)
s=B.a.A(a,d)*2097152+b
this.d=B.a.V(s,d)
this.e=B.a.V(B.a.A(s,d)*2097152+c,d)},
eN(a){var s=this,r=2097152,q=a*s.e,p=a*s.d+B.a.q(q,r)
s.w=B.a.A(q,r)
s.r=B.a.A(p,r)
s.f=a*s.c+B.a.q(p,r)}}
A.jt.prototype={
gj(a){return this.f+this.e-this.w},
aY(a){var s,r,q,p,o,n=this,m=n.e
if(m+a<=n.d)return
s=n.b
r=s!=null
if(r){q=n.w
if(q>0&&m-q>=n.a){p=n.c
B.d.F(p,0,m-q,p,q)
q=n.e
p=n.w
q=n.e=q-p
m=n.y
n.y=m>p?m-p:0
m=n.w=0
o=q
q=m
m=o}if(q===0&&a===n.x&&m>=n.a+a){n.d5(s,n.y,m)
m=n.f
r=n.e
n.f=m+r
n.r=r
n.y=n.e=0
return}}n.i0(a,r)},
d5(a,b,c){var s,r,q
for(s=b;s<c;s=q){r=c-s
r=r<1048576?r:1048576
q=s+r
a.aq(A.E(this.c,s,q))}},
i0(a,b){var s,r,q=this,p=q.e,o=p+a,n=q.d
if(n===0)n=o
s=b?q.w+q.a+2*a:0
while(n<o){n=n<<1>>>0
if(b&&n>=33554432){n=s
break}}if(b&&n>s)n=s
if(n<o)n=o
r=new Uint8Array(n+32)
B.d.H(r,0,p,q.c)
q.c=r
q.d=n},
sjE(a){this.e=A.A(a)}}
A.iU.prototype={
dE(a,b,c){var s,r,q
t.L.a(a)
s=A.e7(B.n,32768)
r=this.jQ(a)
if(r!=null&&r>0){q=A.qG(r,a.length,131072)
s.aY(b<q?b:q)}A.oL(s,b,new A.iX(this,!0,!0,a,s))
return A.qH(s.b_())},
jQ(a){var s,r,q,p,o,n,m,l,k,j
t.L.a(a)
s=a
r=0
q=0
try{m=this.a
for(;;){l=r
if(typeof l!=="number")return l.v()
if(!(l+4<=J.a6(s)))break
A:{p=A.iV(s,r)
l=p
if(typeof l!=="number")return l.aG()
if(l>=407710288){l=p
if(typeof l!=="number")return l.cG()
l=l<=407710303}else l=!1
if(l){l=r
k=r
if(typeof k!=="number")return k.v()
k=A.iV(s,k+4)
if(typeof l!=="number")return l.v()
r=l+(8+k)
break A}if(!J.L(p,4247762216))return null
l=r
if(typeof l!=="number")return l.v()
o=A.oW(s,l+4,J.a6(s),m)
n=o.c
if(n==null)return null
l=q
if(typeof l!=="number")return l.v()
q=l+n
l=r
if(typeof l!=="number")return l.v()
r=this.iJ(s,l+4+o.a,o)}}}catch(j){return null}return q},
iV(b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3
t.hc.a(b7)
s=b4.length
r=0
if(J.L(s,0))throw A.b(A.aG("No frame: the input is empty"))
m=b6==null
l=!m
k=b8 instanceof A.dX
j=b8==null
i=this.a
h=this.b
for(;;){g=r
f=s
if(typeof g!=="number")return g.aH()
if(typeof f!=="number")return A.b_(f)
if(!(g<f))break
A:{g=r
if(typeof g!=="number")return g.v()
f=s
if(typeof f!=="number")return A.b_(f)
if(g+4>f)throw A.b(A.aG("Trailing bytes are not a frame"))
e=A.iV(b4,r)
if(e>=407710288&&e<=407710303){g=r
if(typeof g!=="number")return g.v()
f=s
if(typeof f!=="number")return A.b_(f)
if(g+8>f)throw A.b(A.aG("Skippable frame header is truncated"))
g=r
if(typeof g!=="number")return g.v()
d=A.iV(b4,g+4)
g=r
if(typeof g!=="number")return g.v()
f=s
if(typeof f!=="number")return A.b_(f)
if(g+8+d>f)throw A.b(A.aG("Skippable frame is truncated"))
g=r
if(typeof g!=="number")return g.v()
r=g+(8+d)
break A}if(e!==4247762216)throw A.b(A.aG("Not a zstd frame"))
g=r
if(typeof g!=="number")return g.v()
q=A.oW(b4,g+4,s,i)
p=h
if(q.d!==0)g=p==null||p.a!==q.d
else g=!1
if(g)throw A.b(A.aG("Frame needs dictionary "+q.d))
g=p
c=g==null?null:g.b.length
if(c==null)c=0
g=q.b
f=j?b6:b8
b=new A.jt(g,f,new Uint8Array(0))
b.z=k
o=b
d=q.c
if(m&&d!=null&&d>0){g=s
f=r
if(typeof g!=="number")return g.al()
if(typeof f!=="number")return A.b_(f)
a=q.a
a0=q.b
a0=a0<131072?a0:131072
a1=B.w.q(g-f-4-a+2,3)*a0
if(a1>268435456)a1=268435456
g=d<a1?d:a1
f=q.b
f=f<131072?f:131072
o.aY(c+g+(f*2+128))}if(c>0){g=o
f=p.b
a=f.length
g.aY(a)
B.d.H(g.c,0,a,f)
g.w=g.e=a}g=new Uint8Array(0)
f=new Uint16Array(2048)
a=A.qK()
a0=new Uint32Array(4)
a2=new Uint32Array(4)
a3=new Uint16Array(1440)
a4=new Uint8Array(1440)
a5=new Uint8Array(1440)
a6=new Uint32Array(1440)
a7=new DataView(new ArrayBuffer(0))
a8=new Int32Array(3)
a9=new Int32Array(3)
b0=new Int32Array(3)
b1=new Int16Array(53)
b2=new Uint8Array(512)
a3=new A.fZ(a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,new Uint16Array(53))
a4=a3.giY()
a4.$5(1280,0,$.lA(),35,6)
a4.$5(1376,2,$.lB(),52,6)
a4.$5(1344,1,$.lC(),28,5)
n=new A.iZ(new A.iQ(new A.jf(g,new A.jb(f),a,a0,a2),a3),new Uint32Array(3),A.m0())
g=r
f=q.a
if(typeof g!=="number")return g.v()
r=g+(4+f)
try{g=r
f=n.j5(b4,r,s,o,q,!0,p)
if(typeof g!=="number")return g.v()
r=g+f}finally{if(l){g=o
b3=g.b
if(b3!=null&&g.e>g.w){f=g.y
a=g.w
f=f>a?f:a
g.d5(b3,f,g.e)
g.f=g.f+(g.e-g.w)
g.y=g.r=g.w=g.e=0}}else{b7.toString
B.b.k(b7,A.E(o.c,o.w,o.e))}}}}},
iJ(a,b,c){var s,r,q,p,o,n,m
for(s=a.length,r=b;;){if(r+3>s)throw A.b(A.aG("Block header is truncated"))
if(!(r>=0&&r<s))return A.a(a,r)
q=a[r]
p=r+1
if(!(p<s))return A.a(a,p)
p=a[p]
o=r+2
if(!(o<s))return A.a(a,o)
n=q|p<<8|a[o]<<16
m=n>>>3
r+=3+((n>>>1&3)===1?1:m)
if((n&1)!==0)break}return r+(c.e?4:0)}}
A.iX.prototype={
$1(a){var s=this,r=s.b
return A.oP("zstd",r,s.c,new A.iW(s.a,s.d,r,s.e,a))},
$S:16}
A.iW.prototype={
$0(){var s=this
s.a.iV(s.b,s.c,s.d,null,s.e)
return!0},
$S:7}
A.iY.prototype={
jh(a,b,c){var s,r
t.L.a(a)
s=a.length
r=A.e7(B.n,s<32768?s+64:null)
this.ji(A.dQ(a,B.n,null,null),r,!0,c)
return r.b_()},
jg(a,b){return this.jh(a,b,null)},
ji(a,b,c,d){var s,r,q,p,o,n,m,l
try{q=A.m0()
p=new Uint32Array(3)
o=A.qF()
n=a.gj(0)
m=d==null?this.a:d
new A.j_(q,p,o).jk(a,n,b,!0,this.b,m)}catch(l){s=A.a3(l)
r=A.ch(l)
q=s
if(A.oS(q)&&!(q instanceof A.bW))q=new A.bW("zstd: "+A.G(q),null,null)
A.nk(q,r)}}}
A.dX.prototype={
bX(a){var s=this.c
if((this.d+=a)>s){this.e=!0
throw A.b(A.i6("The decoded data is larger than the "+s+" bytes allowed"))}},
gj(a){return this.b.b},
K(a){this.bX(1)
this.b.K(a)},
b8(a,b){t.L.a(a)
this.bX(a.length)
this.b.b8(a,b)},
aq(a){return this.b8(a,null)},
bS(a){this.bX(a.gj(0))
this.b.bS(a)},
bR(a,b){this.bX(b)
this.b.bR(a,b)},
cL(a,b){return this.b.cL(a,b)}}
A.bR.prototype={
N(a,b,c){var s,r,q=this,p=q.b+c
q.b=p>>>0
s=q.a
r=p>=4294967296?1:0
q.a=s+b+r>>>0},
bT(a,b){var s=this
s.a=(s.a^a)>>>0
s.b=(s.b^b)>>>0},
a_(a,b){var s=this,r=s.b,q=r&65535,p=r>>>16,o=b&65535,n=b>>>16,m=q*o,l=q*n,k=p*o,j=(m>>>16)+(l&65535)+(k&65535)
s.a=(j>>>16)+(l>>>16)+(k>>>16)+p*n+A.ou(s.a,b)+A.ou(r,a)>>>0
s.b=(m&65535|(j&65535)<<16)>>>0},
aE(a){var s=this,r=32-a,q=s.a,p=B.a.B(q,a),o=s.b,n=B.a.aj(o,r)
s.b=(B.a.B(o,a)|B.a.aj(q,r))>>>0
s.a=(p|n)>>>0},
cJ(a){var s,r,q=this
if(a>=32){q.b=B.a.aj(q.a,a-32)
q.a=0
return}s=B.a.bo(q.b,a)
r=q.a
q.b=(s|B.a.m(r,32-a))>>>0
q.a=B.a.bo(r,a)}}
A.iI.prototype={
gcP(){var s,r=this,q=r.z
if(q===$){s=A.k(r.y,0,null)
r.z!==$&&A.oZ()
r.z=s
q=s}return q},
ag(){var s,r=this,q=3266489917,p=r.c,o=p.a=r.a,n=p.b=r.b
p.N(0,2654435761,2246822535)
p.N(0,q,668265295)
p=r.d
p.a=o
p.b=n
p.N(0,q,668265295)
p=r.e
p.a=o
p.b=n
p=r.f
p.a=o
p.b=n
s=n-2246822535
p.b=s>>>0
n=s<0?1:0
p.a=o-2654435761-n>>>0
r.x=r.w=0},
ap(a,b,c){var s,r,q,p,o,n=this
if(c<=0)return
n.w+=c
s=n.x
if(s>0){r=32-s
if(c<r){B.d.F(n.y,s,s+c,a,b)
n.x+=c
return}B.d.F(n.y,s,32,a,b)
n.e8(n.gcP(),0,1)
n.x=0
q=b+r
p=c-r}else{p=c
q=b}o=B.a.n(p,5)
if(o>0){n.e8(A.k(a,0,null),q,o)
s=o<<5>>>0
q+=s
p-=s}if(p>0){B.d.F(n.y,0,p,a,q)
n.x=p}},
bl(){var s,r,q,p,o,n,m=this,l=4294967296,k=3266489917,j=668265295,i=2654435761,h=2246822535,g=2654435833,f=new A.bR(0,0)
if(m.w>=32){s=m.r
r=m.c
q=r.a
p=r.b
s.a=q
s.b=p
s.aE(1)
p=s.a
s=s.b
f.a=p
f.b=s
s=m.d
m.cN(f,s,7)
p=m.e
m.cN(f,p,12)
q=m.f
m.cN(f,q,18)
m.c4(f,r)
m.c4(f,s)
m.c4(f,p)
m.c4(f,q)}else{f.a=m.a
f.b=m.b
f.N(0,668265263,374761413)}s=m.w
f.N(0,B.a.q(s,l),B.a.A(s,l))
o=m.x
for(s=m.r,n=0;o>=8;){s.b=s.a=0
r=m.gcP()
q=r.getUint32(n+4,!0)
r=r.getUint32(n,!0)
p=$.hC()
p.a=q
p.b=r
p.a_(k,j)
s.N(0,p.a,p.b)
s.aE(31)
s.a_(i,h)
p=s.a
r=s.b
f.a=(f.a^p)>>>0
f.b=(f.b^r)>>>0
f.aE(27)
f.a_(i,h)
f.N(0,2246822519,3266489955)
n+=8
o-=8}if(o>=4){r=m.gcP().getUint32(n,!0)
s.a=0
s.b=r
s.a_(i,h)
f.bT(s.a,s.b)
f.aE(23)
f.a_(k,j)
f.N(0,374761393,g)
n+=4
o-=4}for(r=m.y;o>0;){if(!(n<32))return A.a(r,n)
q=r[n]
s.a=0
s.b=q
s.a_(668265263,374761413)
q=s.a
p=s.b
f.a=(f.a^q)>>>0
f.b=(f.b^p)>>>0
f.aE(11)
f.a_(i,h);++n;--o}s=$.hC()
r=f.a
q=f.b
s.a=r
s.b=q
s.cJ(33)
f.bT(s.a,s.b)
f.a_(k,j)
q=f.a
r=f.b
s.a=q
s.b=r
s.cJ(29)
f.bT(s.a,s.b)
f.a_(374761393,g)
r=f.a
q=f.b
s.a=r
s.b=q
s.cJ(32)
f.bT(s.a,s.b)
return f},
e8(a,b,c){var s,r,q,p,o,n,m,l,k,j=this,i=3266489917,h=668265295,g=2654435761,f=2246822535
for(s=j.c,r=j.d,q=j.e,p=j.f,o=b,n=0;n<c;++n){m=a.getUint32(o+4,!0)
l=a.getUint32(o,!0)
k=$.hC()
k.a=m
k.b=l
k.a_(i,h)
s.N(0,k.a,k.b)
s.aE(31)
s.a_(g,f)
l=a.getUint32(o+12,!0)
m=a.getUint32(o+8,!0)
k.a=l
k.b=m
k.a_(i,h)
r.N(0,k.a,k.b)
r.aE(31)
r.a_(g,f)
m=a.getUint32(o+20,!0)
l=a.getUint32(o+16,!0)
k.a=m
k.b=l
k.a_(i,h)
q.N(0,k.a,k.b)
q.aE(31)
q.a_(g,f)
l=a.getUint32(o+28,!0)
m=a.getUint32(o+24,!0)
k.a=l
k.b=m
k.a_(i,h)
p.N(0,k.a,k.b)
p.aE(31)
p.a_(g,f)
o+=32}},
cN(a,b,c){var s=this.r,r=b.a,q=b.b
s.a=r
s.b=q
s.aE(c)
a.N(0,s.a,s.b)},
c4(a,b){var s=this.r
s.b=s.a=0
A.qC(s,b.a,b.b)
a.bT(s.a,s.b)
a.a_(2654435761,2246822535)
a.N(0,2246822519,3266489955)}}
A.bW.prototype={}
A.dC.prototype={}
A.eZ.prototype={}
A.dG.prototype={
eA(){return"ByteOrder."+this.b}}
A.jI.prototype={}
A.fm.prototype={
gj(a){var s=this.b
return s==null?0:s.length-this.c},
h5(a,b){var s,r=this,q=r.b
if(q==null)return A.dQ(A.i([],t.t),B.n,null,null)
if(b==null)b=r.c
if(a==null){s=r.d
s===$&&A.e()
a=s-b}return A.dQ(q,r.a,a,b)},
cA(){var s,r=this.b
r.toString
s=this.c++
if(!(s>=0&&s<r.length))return A.a(r,s)
return r[s]},
jS(a){var s,r,q=this,p=q.b
if(p==null||a>p.length-q.c)return null
s=q.c
r=A.E(p,s,s+a)
q.c+=a
return r},
jJ(a,b,c){var s,r,q,p=this.b
if(p==null)return 0
s=p.length
r=this.c
q=s-r
q=c>q?q:c
if(q<=0)return 0
B.d.F(a,b,b+q,p,r)
this.c+=q
return q},
fO(){var s,r,q,p,o=this,n=o.b
if(n==null)return new Uint8Array(0)
s=o.gj(0)
r=n.length
q=o.c
p=r-q
if(s<0||s>p)s=p
if(q<0)throw A.b(A.ad(q,0,r,"position",null))
return J.ck(B.d.gR(n),o.b.byteOffset+o.c,s)}}
A.fn.prototype={
dS(){var s=this,r=s.cA(),q=s.cA(),p=s.cA(),o=s.cA()
if(s.a===B.G)return(r<<24|q<<16|p<<8|o)>>>0
return(o<<24|p<<16|q<<8|r)>>>0},
dR(a){var s=this,r=s.h5(a,s.c)
s.c=s.c+r.gj(0)
return r},
sdz(a){this.a=t.B.a(a)}}
A.bc.prototype={
b_(){return J.ck(B.d.gR(this.c),this.c.byteOffset,this.b)},
aY(a){var s,r=this.c
if(a>r.length){s=new Uint8Array(a)
B.d.H(s,0,this.b,r)
this.c=s}},
K(a){var s,r,q=this
if(q.b===q.c.length)q.hS()
s=q.c
r=q.b++
s.$flags&2&&A.c(s)
if(!(r>=0&&r<s.length))return A.a(s,r)
s[r]=a},
b8(a,b){var s,r,q,p,o=this
t.L.a(a)
if(b==null)b=a.length
while(s=o.b,r=s+b,q=o.c,p=q.length,r>p)o.c1(r-p)
B.d.H(q,s,r,a)
o.b+=b},
aq(a){return this.b8(a,null)},
bS(a){var s,r,q,p,o=this,n=a.gj(0)
while(s=o.b,r=s+n,q=o.c,p=q.length,r>p)o.c1(r-p)
p=a.b
if(p!=null)B.d.F(q,s,r,p,a.c)
o.b+=n
return},
bR(a,b){var s,r,q,p,o,n,m,l,k,j,i=this
while(s=i.b,r=s+b,q=i.c,p=q.length,r>p)i.c1(r-p)
o=s-a
if(a>=b)B.d.F(q,s,r,q,o)
else for(n=q.$flags|0,m=o;s<r;s=l,m=k){l=s+1
k=m+1
if(!(m>=0&&m<p))return A.a(q,m)
j=q[m]
n&2&&A.c(q)
if(!(s>=0))return A.a(q,s)
q[s]=j}i.b+=b},
cL(a,b){var s=this
if(b==null)b=s.b
else if(b<0)b=s.b+b
return J.ck(B.d.gR(s.c),s.c.byteOffset+a,b-a)},
c1(a){var s,r=this.c,q=r.length,p=q+(a==null?1:a),o=q===0?32768:q*2
if(o<p)o=p
s=new Uint8Array(o)
B.d.H(s,0,this.b,r)
this.c=s},
hS(){return this.c1(null)},
gj(a){return this.b}}
A.c3.prototype={
b_(){return this.cL(0,this.gj(this))},
sdz(a){this.a=t.B.a(a)}}
A.hM.prototype={}
A.eS.prototype={
aF(){var s=this
return A.cs(["packageName",s.a,"versionName",s.b,"versionCode",s.c,"certificateSha256",s.d,"replacedSlots",s.e,"bytes",s.f,"bindingPatchApplied",s.r],t.N,t.K)}}
A.lb.prototype={
$2(a,b){A.an(this.a)
this.b.$2(a,b)},
$S:1}
A.l8.prototype={
$2(a,b){this.a.$2(0.06+a*0.4,b)},
$S:1}
A.l9.prototype={
$2(a,b){return this.a.$2(0.46+a*0.29,"writingApk")},
$S:1}
A.la.prototype={
$2(a,b){return this.a.$2(0.75+a*0.22,"signing")},
$S:1}
A.l3.prototype={
$1(a){var s
t.I.a(a)
s=A.aJ("^classes(\\d*)\\.dex$",!0)
return s.b.test(a.a)},
$S:43}
A.l4.prototype={
$1(a){var s=0,r=A.x(t.W),q,p=this,o,n,m,l,k,j,i,h,g,f,e
var $async$$1=A.y(function(b,c){if(b===1)return A.u(c,r)
for(;;)switch(s){case 0:f=p.a
if(f.ae(a)){f=f.t(0,a)
f.toString
q=f
s=1
break}o=p.b,n=o.length,m=p.d,l=p.c,k=null,j=0
case 3:if(!(j<o.length)){s=5
break}i=o[j]
h=l.$0()
if(h==null?!1:h)A.d(B.k)
e=A
s=6
return A.j(m.af(i.a,33554432),$async$$1)
case 6:g=e.v1(c,a)
if(g==null){s=4
break}if(k!=null)throw A.b(A.b1("unsupportedApk","Duplicate Application definition: "+a,null))
k=g
case 4:o.length===n||(0,A.W)(o),++j
s=3
break
case 5:if(k==null)throw A.b(A.b1("unsupportedApk","Missing Application definition: "+a,null))
f.i(0,a,k)
q=k
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$$1,r)},
$S:24}
A.ha.prototype={}
A.kO.prototype={
$1(a){return A.r(a).toUpperCase()},
$S:17}
A.kP.prototype={
$2(a,b){var s
if(a<0.1)s="unpackingRsg"
else s=a<0.4?"injecting":"repackingRsg"
return this.a.$2(a,s)},
$S:1}
A.kE.prototype={
$1(a){return this.a.getUint32(a,!0)},
$S:6}
A.bU.prototype={}
A.kG.prototype={
$1(a){return new A.bU(this.c,a==null,a)},
$0(){return this.$1(null)},
$S:63}
A.kv.prototype={
$1(a){return A.kw(a)},
$S:25}
A.lh.prototype={
$1(a){return this.a.bI(0,new A.li(a))},
$S:8}
A.li.prototype={
$1(a){return B.e.G(this.a,A.r(a))},
$S:8}
A.hN.prototype={}
A.k8.prototype={}
A.kH.prototype={
$1(a){var s,r=t.c2.a(a).c
if(r!==0){s=this.a
r=s.p(r+12)>=2&&s.p(r+16)===987154}else r=!1
return r},
$S:26}
A.cG.prototype={}
A.cD.prototype={}
A.kA.prototype={
$1(a){t.e1.a(a)
return a.a===this.a&&a.d},
$S:27}
A.jJ.prototype={
he(a){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=h.a,f=g.length,e=!0
if(f>=112){if(0>=f)return A.a(g,0)
if(g[0]===100){if(1>=f)return A.a(g,1)
if(g[1]===101){if(2>=f)return A.a(g,2)
if(g[2]===120){if(3>=f)return A.a(g,3)
if(g[3]===10){if(7>=f)return A.a(g,7)
e=g[7]!==0}}}}}if(e)throw A.b(B.c1)
s=A.bL(B.d.aP(g,4,7),0,null)
if(!A.ct(["035","037","038","039","040"],t.N).G(0,s))throw A.b(A.b1("unsupportedApk","Unsupported DEX version "+s,null))
if(h.p(32)!==f||h.p(36)!==112||h.p(40)!==305419896)throw A.b(B.bI)
if(h.p(8)!==A.of(g,12))throw A.b(B.cq)
g=B.a8.I(A.E(g,32,null))
r=J.cX(20,t.S)
for(q=0;q<20;++q)r[q]=q
if(!B.b.ck(r,new A.jL(h,g.a)))throw A.b(B.bL)
g=h.p(108)
h.c!==$&&A.dr()
h.c=g
if(g<112||B.a.A(g,4)!==0||h.p(104)!==f-g)throw A.b(B.bR)
p=h.p(44)
o=h.p(48)
if(p===0?o!==0:!h.c3(o,p))throw A.b(B.c3)
n=A.i([],t.u)
for(e=h.b,m=0;m<6;++m){l=B.dy[m]
k=l.a
if(!(k>=0&&k<=f&&4<=f-k))A.d(B.c)
j=e.getUint32(k,!0)
k+=4
if(!(k>=0&&k<=f&&4<=f-k))A.d(B.c)
i=e.getUint32(k,!0)
if(j===0){if(i!==0)throw A.b(B.bW)}else{if(i<112||B.a.A(i,4)!==0||j>B.a.V(g-i,l.b)||i>g)throw A.b(B.by)
B.b.k(n,new A.a2(i,i+j*l.b))}}B.b.bh(n,new A.jM())
for(g=n.length,q=1;q<g;++q)if(n[q].a<n[q-1].b)throw A.b(B.d3)
h.ib()},
c3(a,b){var s=!1
if(a>=0){s=this.a.length
s=a<=s&&b<=s-a}return s},
b0(a,b){var s=this.c
s===$&&A.e()
if(a<s)throw A.b(B.v)
if(!this.c3(a,b))A.d(B.c)},
hC(a){return this.b0(a,1)},
M(a){if(!this.c3(a,2))A.d(B.c)
return this.b.getUint16(a,!0)},
p(a){if(!this.c3(a,4))A.d(B.c)
return this.b.getUint32(a,!0)},
ib(){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=g.p(52)
g.b0(f,4)
s=g.p(f)
if(B.a.A(f,4)!==0||s>B.a.q(g.a.length-f-4,12))throw A.b(B.bF)
r=A.am(t.S,t.R)
for(q=g.b,p=f+4,o=g.a.length,n=-1,m=0;m<s;++m,n=h){l=p+m*12
if(!(l<=o&&2<=o-l))A.d(B.c)
k=q.getUint16(l,!0)
j=l+4
if(!(j<=o&&4<=o-j))A.d(B.c)
i=q.getUint32(j,!0)
j=l+8
if(!(j<=o&&4<=o-j))A.d(B.c)
h=q.getUint32(j,!0)
j=l+2
if(!(j<=o&&2<=o-j))A.d(B.c)
if(q.getUint16(j,!0)!==0||i===0||h>=o||h<n||r.ae(k))throw A.b(B.ca)
r.i(0,k,new A.a2(i,h))}if(!J.L(r.t(0,0),B.eB)||!J.L(r.t(0,4096),new A.a2(1,f)))throw A.b(B.cL)
for(m=1;m<=6;++m){p=m*8
j=48+p
if(!(j<=o&&4<=o-j))A.d(B.c)
i=q.getUint32(j,!0)
p=52+p
if(!(p<=o&&4<=o-p))A.d(B.c)
h=q.getUint32(p,!0)
if(i===0?r.ae(m):!J.L(r.t(0,m),new A.a2(i,h)))throw A.b(B.bj)}},
a6(a){var s,r,q,p,o,n
for(s=this.a,r=s.length,q=0,p=0;p<5;++p,a=o){if(!(a<=r&&1<=r-a))A.d(B.c)
o=a+1
if(!(a<r))return A.a(s,a)
n=s[a]
if(p===4&&n>15)throw A.b(B.bx)
q+=(n&127)*B.a.B(1,p*7)
if((n&128)===0)return new A.a2(q,o)}throw A.b(B.c7)},
W(a){if(a>=this.p(56))throw A.b(B.bb)
return this.d.fI(a,new A.jK(this,a))},
b5(a){var s=this
if(a>=s.p(64))throw A.b(B.l)
return s.W(s.p(s.p(68)+a*4))},
bM(a){var s,r=this,q=r.p(80)
if(a>=q)throw A.b(B.bG)
s=r.p(84)+a*8
return r.b5(r.M(s))+"->"+r.W(r.p(s+4))+":"+r.b5(r.M(s+2))},
jr(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=f.p(52),d=f.p(e)
for(s=f.b,r=f.a.length,q=e+4,p=0;p<d;++p){o=q+p*12
if(!(o<=r&&2<=r-o))A.d(B.c)
if(s.getUint16(o,!0)!==8)continue
n=o+4
if(!(n<=r&&4<=r-n))A.d(B.c)
m=s.getUint32(n,!0)
n=o+8
if(!(n<=r&&4<=r-n))A.d(B.c)
l=s.getUint32(n,!0)
n=f.c
n===$&&A.e()
if(l<n)A.d(B.v)
if(!(l<=r&&m*8<=r-l))A.d(B.c)
if(B.a.A(l,4)!==0)throw A.b(B.ac)
for(k=0;k<m;++k){j=l+k*8
if(!(j<=r&&2<=r-j))A.d(B.c)
i=s.getUint16(j,!0)
n=j+4
if(!(n<=r&&2<=r-n))A.d(B.c)
h=s.getUint16(n,!0)
n=!0
if(i<=8){g=j+2
if(!(g<=r&&2<=r-g))A.d(B.c)
if(s.getUint16(g,!0)===0){n=j+6
if(!(n<=r&&2<=r-n))A.d(B.c)
n=s.getUint16(n,!0)!==0}}if(n)throw A.b(B.ae)
if(i>=4){if(f.aC(h)===u.k)return!0}else f.bM(h)}}return!1},
aC(a){return this.e.fI(a,new A.jN(this,a))},
f5(a){var s,r,q,p,o,n,m
for(s=this.a,r=s.length,q=0,p=0,o=0;o<5;++o,a=n){if(!(a<=r&&1<=r-a))A.d(B.c)
n=a+1
if(!(a<r))return A.a(s,a)
m=s[a]
if(o===4&&m>7&&m<120)throw A.b(B.bK)
q+=(m&127)*B.a.B(1,p)
p+=7
if((m&128)===0)return new A.a2((m&64)!==0?q-B.a.B(1,p):q,n)}throw A.b(B.c6)},
hu(a8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=this,a5=a4.p(a8+12),a6=a4.M(a8+6),a7=a8+16+a5*2
if(a6===0)return a7
if((a5&1)===1){if(a4.M(a7)!==0)throw A.b(B.aj)
a7+=2}s=a6*8
a4.b0(a7,s+1)
r=a7+s
q=a4.a6(r)
p=q.b
s=q.a
o=a4.a.length
if(s>o-p)throw A.b(B.ah)
n=A.aS(t.S)
for(m=a4.b,l=64<=o,k=4<=o-64,j=68<=o,i=4<=o-68,h=0;h<s;++h){n.k(0,p-r)
g=a4.f5(p)
p=g.b
f=g.a
e=Math.abs(f)
if(!(l&&k))A.d(B.c)
if(e>m.getUint32(64,!0))throw A.b(B.al)
for(d=0;d<e;++d){c=a4.a6(p)
b=c.a
if(!(l&&k))A.d(B.c)
if(b>=m.getUint32(64,!0))A.d(B.l)
if(!(j&&i))A.d(B.c)
b=m.getUint32(68,!0)+b*4
if(!(b<=o&&4<=o-b))A.d(B.c)
a4.W(m.getUint32(b,!0))
a=a4.a6(c.b)
p=a.b
if(a.a>=a5)throw A.b(B.ab)}if(f<=0){a=a4.a6(p)
p=a.b
if(a.a>=a5)throw A.b(B.ab)}}for(a0=0,h=0;h<a6;++h,a0=a3){a1=a7+h*8
if(!(a1<=o&&4<=o-a1))A.d(B.c)
a2=m.getUint32(a1,!0)
s=a1+4
if(!(s<=o&&2<=o-s))A.d(B.c)
a3=a2+m.getUint16(s,!0)
s=!0
if(a2>=a0)if(a2<a3)if(a3<=a5){s=a1+6
if(!(s<=o&&2<=o-s))A.d(B.c)
s=!n.G(0,m.getUint16(s,!0))}if(s)throw A.b(B.ai)}return p},
fX(a9,b0,b1,b2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8=this
t.cJ.a(b0)
s=a9.c
r=a8.p(s+12)
q=a8.M(s+6)
if(q===0)return!0
p=s+16+r*2
if((r&1)===1){if(a8.M(p)!==0)throw A.b(B.aj)
p+=2}o=q*8
a8.b0(p,o+1)
n=p+o
m=a8.a6(n)
l=m.b
o=m.a
k=a8.a.length
if(o>k-l)throw A.b(B.ah)
j=A.aS(t.S)
for(i=a8.b,h=64<=k,g=4<=k-64,f=68<=k,e=4<=k-68,d=0;d<o;++d){j.k(0,l-n)
c=a8.f5(l)
l=c.b
b=c.a
a=Math.abs(b)
if(!(h&&g))A.d(B.c)
if(a>i.getUint32(64,!0))throw A.b(B.al)
for(a0=0;a0<a;++a0){a1=a8.a6(l)
a2=a1.a
if(!(h&&g))A.d(B.c)
if(a2>=i.getUint32(64,!0))A.d(B.l)
if(!(f&&e))A.d(B.c)
a2=i.getUint32(68,!0)+a2*4
if(!(a2<=k&&4<=k-a2))A.d(B.c)
a8.W(i.getUint32(a2,!0))
a3=a8.a6(a1.b)
l=a3.b
a2=a3.a
if(b0.G(0,a2))a2=a2>=b1&&a2<b2
else a2=!0
if(a2)return!1}if(b<=0){a3=a8.a6(l)
l=a3.b
b=a3.a
if(b0.G(0,b))b=b>=b1&&b<b2
else b=!0
if(b)return!1}}for(a4=0,d=0;d<q;++d,a4=a7){a5=p+d*8
if(!(a5<=k&&4<=k-a5))A.d(B.c)
a6=i.getUint32(a5,!0)
o=a5+4
if(!(o<=k&&2<=k-o))A.d(B.c)
a7=a6+i.getUint16(o,!0)
o=!0
if(a6>=a4)if(a6<a7)if(a7<=r)if(b0.G(0,a6))if(!(a7!==r&&!b0.G(0,a7))){o=a5+6
if(!(o<=k&&2<=k-o))A.d(B.c)
o=!j.G(0,i.getUint16(o,!0))}if(o)throw A.b(B.ai)
if(a6<b2&&a7>b1)return!1}return!0},
iN(a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=this
if(a2>=a1.p(88))throw A.b(B.aa)
s=a1.p(92)+a2*8
r=a1.M(s)
q=a1.M(s+2)
p=a1.p(s+4)
if(r!==a3||q>=a1.p(72))throw A.b(B.bE)
o=a1.b5(r)
n=a1.W(p)
m=a1.p(76)+q*12
l=a1.W(a1.p(m))
k=a1.b5(a1.p(m+4))
j=a1.p(m+8)
if(j!==0){a1.b0(j,4)
i=a1.p(j)
if(B.a.A(j,4)!==0||i>B.a.q(a1.a.length-j-4,2))throw A.b(B.T)
for(h=a1.b,g=j+4,f=a1.a.length,e=64<=f,d=4<=f-64,c=68<=f,b=4<=f-68,a=0;a<i;++a){a0=g+a*2
if(!(a0<=f&&2<=f-a0))A.d(B.c)
a0=h.getUint16(a0,!0)
if(!(e&&d))A.d(B.c)
if(a0>=h.getUint32(64,!0))A.d(B.l)
if(!(c&&b))A.d(B.c)
a0=h.getUint32(68,!0)+a0*4
if(!(a0<=f&&4<=f-a0))A.d(B.c)
a1.W(h.getUint32(a0,!0))}}else i=0
return o===u.u&&n==="NeedLoadCacheLib"&&l==="Z"&&k==="Z"&&i===0},
dV(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=this,a6=A.i([],t.gu),a7=A.aS(t.N),a8=A.i([],t.u),a9=a5.f,b0=a5.b,b1=a5.a.length,b2=a5.r,b3=88<=b1,b4=4<=b1-88,b5=t.S,b6=t.h9,b7=b6.h("bG<ac.E>"),b8=80<=b1,b9=4<=b1-80,c0=84<=b1,c1=4<=b1-84,c2=b6.h("ac.E"),c3=t.t,c4=96<=b1,c5=4<=b1-96,c6=100<=b1,c7=4<=b1-100,c8=64<=b1,c9=4<=b1-64,d0=68<=b1,d1=4<=b1-68,d2=0
for(;;){if(!(c4&&c5))A.d(B.c)
if(!(d2<b0.getUint32(96,!0)))break
A:{if(!(c6&&c7))A.d(B.c)
s=b0.getUint32(100,!0)+d2*32
if(!(s<=b1&&4<=b1-s))A.d(B.c)
r=b0.getUint32(s,!0)
if(!(c8&&c9))A.d(B.c)
if(r>=b0.getUint32(64,!0))A.d(B.l)
if(!(d0&&d1))A.d(B.c)
q=b0.getUint32(68,!0)+r*4
if(!(q<=b1&&4<=b1-q))A.d(B.c)
p=a5.W(b0.getUint32(q,!0))
if(!a7.k(0,p))throw A.b(B.bt)
q=s+24
if(!(q<=b1&&4<=b1-q))A.d(B.c)
o=b0.getUint32(q,!0)
if(o===0)break A
q=a5.c
q===$&&A.e()
if(o<q)A.d(B.v)
if(!(o<=b1&&1<=b1-o))A.d(B.c)
n=A.i([],c3)
for(m=0;m<4;++m){l=a5.a6(o)
B.b.k(n,l.a)
o=l.b}k=new A.cw(n,0,2,b6)
k.hd(n,0,2,b5)
k=new A.bG(k,k.gj(0),b7)
while(k.u()){j=k.d
if(j==null)j=c2.a(j)
if(!(b8&&b9))A.d(B.c)
if(j>b0.getUint32(80,!0))throw A.b(B.cm)
for(i=0,m=0;m<j;++m){h=a5.a6(o)
g=h.a
i+=g
o=a5.a6(h.b).b
if(!(b8&&b9))A.d(B.c)
f=!0
if(i<b0.getUint32(80,!0))if(!(m!==0&&g===0)){if(!(c0&&c1))A.d(B.c)
g=b0.getUint32(84,!0)+i*8
if(!(g<=b1&&2<=b1-g))A.d(B.c)
g=b0.getUint16(g,!0)!==r}else g=f
else g=f
if(g)throw A.b(B.bo)}}e=A.aS(b5)
for(k=p===u.u,d=2;d<4;++d){if(!(d<n.length))return A.a(n,d)
c=n[d]
if(!(b3&&b4))A.d(B.c)
if(c>b0.getUint32(88,!0))throw A.b(B.c_)
for(j=d===2,i=0,m=0;m<c;++m){h=a5.a6(o)
g=h.a
i+=g
b=a5.a6(h.b)
a=a5.a6(b.b)
o=a.b
if(e.k(0,i))g=m!==0&&g===0
else g=!0
if(g)throw A.b(B.cP)
a0=a5.iN(i,r)
g=a.a
if(g!==0){if(g<q)A.d(B.v)
if(!(g<=b1&&16<=b1-g))A.d(B.c)
f=!0
if(B.a.A(g,4)===0){if(!(g<=b1&&2<=b1-g))A.d(B.c)
a1=b0.getUint16(g,!0)
a2=g+2
if(!(a2<=b1&&2<=b1-a2))A.d(B.c)
if(a1>=b0.getUint16(a2,!0)){f=g+12
if(!(f<=b1&&4<=b1-f))A.d(B.c)
f=b0.getUint32(f,!0)>B.a.q(b1-g-16,2)}}if(f)throw A.b(B.d_)
f=g+8
if(!(f<=b1&&4<=b1-f))A.d(B.c)
a3=b0.getUint32(f,!0)
if(a3!==0){if(a3<q)A.d(B.v)
if(!(a3<=b1&&1<=b1-a3))A.d(B.c)}B.b.k(a8,new A.a2(g,a5.hu(g)))}a4=new A.cG(i,b.a,g,j)
B.b.k(a9,a4)
if(k)B.b.k(b2,a4)
if(a0)B.b.k(a6,a4)}}}++d2}B.b.bh(a8,new A.jP())
for(a9=a8.length,d2=1;d2<a9;++d2)if(a8[d2].a<a8[d2-1].b)throw A.b(B.cb)
return a6}}
A.jL.prototype={
$1(a){var s,r
A.A(a)
s=this.a.a
r=12+a
if(!(r>=0&&r<s.length))return A.a(s,r)
r=s[r]
s=this.b
if(!(a>=0&&a<s.length))return A.a(s,a)
return r===s[a]},
$S:9}
A.jM.prototype={
$2(a,b){var s=t.R
return B.a.J(s.a(a).a,s.a(b).a)},
$S:18}
A.jK.prototype={
$0(){var s,r,q,p,o,n,m,l,k,j,i=this.a,h=i.p(i.p(60)+this.b*4)
i.hC(h)
s=i.a6(h)
h=s.b
r=A.i([],t.t)
for(q=s.a,i=i.a,p=i.length;;){if(!(h<=p&&1<=p-h))A.d(B.c)
o=h+1
if(!(h<p))return A.a(i,h)
n=i[h]
if(n===0)break
if(n<128){B.b.k(r,n)
h=o}else if((n&224)===192){if(!(o<=p&&1<=p-o))A.d(B.c)
h=o+1
if(!(o<p))return A.a(i,o)
m=i[o]
l=(n&31)*64+(m&63)
if((m&192)===128)k=l<128&&l!==0
else k=!0
if(k)throw A.b(B.U)
B.b.k(r,l)}else{if((n&240)===224){if(!(o<=p&&2<=p-o))A.d(B.c)
h=o+1
if(!(o<p))return A.a(i,o)
m=i[o]
o=h+1
if(!(h<p))return A.a(i,h)
j=i[h]
l=(n&15)*4096+(m&63)*64+(j&63)
if((m&192)!==128||(j&192)!==128||l<2048)throw A.b(B.U)
B.b.k(r,l)}else throw A.b(B.U)
h=o}if(r.length>q)throw A.b(B.ad)}if(r.length!==q)throw A.b(B.ad)
return A.bL(r,0,null)},
$S:19}
A.jN.prototype={
$0(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this.b,b=this.a,a=b.p(88)
if(c>=a)throw A.b(B.aa)
s=b.p(92)+c*8
r=b.b5(b.M(s))
q=b.W(b.p(s+4))
p=b.M(s+2)
if(p>=b.p(72))throw A.b(B.a9)
o=b.p(76)+p*12
n=b.b5(b.p(o+4))
m=b.p(o+8)
l=A.i([],t.s)
if(m!==0){b.b0(m,4)
k=b.p(m)
if(B.a.A(m,4)!==0||k>B.a.q(b.a.length-m-4,2))throw A.b(B.T)
for(c=m+4,a=b.a.length,j=64<=a,i=4<=a-64,h=68<=a,g=4<=a-68,f=b.b,e=0;e<k;++e){d=c+e*2
if(!(d<=a&&2<=a-d))A.d(B.c)
d=f.getUint16(d,!0)
if(!(j&&i))A.d(B.c)
if(d>=f.getUint32(64,!0))A.d(B.l)
if(!(h&&g))A.d(B.c)
d=f.getUint32(68,!0)+d*4
if(!(d<=a&&4<=a-d))A.d(B.c)
B.b.k(l,b.W(f.getUint32(d,!0)))}}c=new A.jO()
if(b.W(b.p(o))!==J.pD(c.$1(n),new A.aC(l,t.dG.a(c),t.dv).bx(0)))throw A.b(B.cA)
return r+"->"+q+"("+B.b.bx(l)+")"+n},
$S:19}
A.jO.prototype={
$1(a){A.r(a)
return B.e.ac(a,"L")||B.e.ac(a,"[")?"L":a},
$S:17}
A.jP.prototype={
$2(a,b){var s=t.R
return B.a.J(s.a(a).a,s.a(b).a)},
$S:18}
A.dw.prototype={
ct(a){var s=t.z
s=A.nt(a.aF(),s,s)
s.b6(0,this.aF())
return A.pS(s)},
aF(){var s,r,q,p,o=this,n=t.N,m=A.am(n,t.K)
for(s=A.cs(["stage",o.a,"operation",o.b,"errorType",o.c,"message",o.d,"location",o.e,"storageSample",o.f,"browser",o.as,"platform",o.at,"outputMode",o.ax],n,t.dk),s=new A.a8(s,A.q(s).h("a8<1,2>")).gE(0);s.u();){r=s.d
q=A.lu(r.b)
if(typeof q=="string")m.i(0,r.a,q)}for(s=A.cs(["bytesWritten",o.r,"requiredBytes",o.w,"previousAvailableBytes",o.x,"availableBytes",o.y,"storageQuotaBytes",o.z,"storageUsageBytes",o.Q,"writeOffset",o.CW,"writeChunkSize",o.cx,"requestedEndOffset",o.cy,"currentOutputFileSize",o.db,"truncateLength",o.dx,"browserRemainingQuotaBytes",o.dy,"previousBrowserRemainingQuotaBytes",o.fr,"storageQuotaBeforeCleanupBytes",o.fx,"storageUsageBeforeCleanupBytes",o.fy,"storageQuotaAfterCleanupBytes",o.go,"storageUsageAfterCleanupBytes",o.id],n,t.h6),s=new A.a8(s,A.q(s).h("a8<1,2>")).gE(0);s.u();){r=s.d
p=r.b
if(p!=null&&p>=0)m.i(0,r.a,p)}for(n=A.cs(["persistentStorage",o.ay,"likelyStaticQuota",o.ch],n,t.b),n=new A.a8(n,A.q(n).h("a8<1,2>")).gE(0);n.u();){r=n.d
s=r.b
if(s!=null)m.i(0,r.a,s)}return m}}
A.hL.prototype={
$1(a){var s=this.a
return typeof s.t(0,a)=="string"?A.lu(A.r(s.t(0,a))):null},
$S:31}
A.hJ.prototype={
$1(a){var s=this.a
return A.cM(s.t(0,a))&&J.pE(s.t(0,a),0)?A.A(s.t(0,a)):null},
$S:32}
A.hK.prototype={
$1(a){var s=this.a
return A.kK(s.t(0,a))?A.kw(s.t(0,a)):null},
$S:33}
A.eR.prototype={}
A.hO.prototype={
bf(){var s=0,r=A.x(t.H),q=this,p,o
var $async$bf=A.y(function(a,b){if(a===1)return A.u(b,r)
for(;;)switch(s){case 0:q.b.$1("checkLocalOutput")
p=q.a
if(!B.e.b7(A.r(p.name).toLowerCase(),".apk"))throw A.b(B.aM)
o=A
s=2
return A.j(A.J(A.p(p.getFile()),t.m),$async$bf)
case 2:if(o.A(b.size)!==0)throw A.b(B.aO)
return A.v(null,r)}})
return A.w($async$bf,r)},
am(a,b,c,d){t.e.a(c)
t.k.a(d)
return this.j0(a,t.fL.a(b),c,d)},
j0(a,b,c,d){var s=0,r=A.x(t.H),q=1,p=[],o=this,n,m,l,k,j,i,h,g,f,e
var $async$am=A.y(function(a0,a1){if(a0===1){p.push(a1)
s=q}for(;;)switch(s){case 0:A.an(c)
s=2
return A.j(o.bf(),$async$am)
case 2:A.an(c)
l=o.b
l.$1("openLocalOutput")
k=o.a
j=t.m
s=3
return A.j(A.J(A.p(k.createWritable({keepExistingData:!1,mode:"exclusive"})),j),$async$am)
case 3:n=a1
o.d=n
q=5
s=8
return A.j(a.bA(new A.hP(o,c,n),c,d),$async$am)
case 8:A.an(c)
s=9
return A.j(o.bf(),$async$am)
case 9:A.an(c)
i=b.$0()
s=10
return A.j(i instanceof A.S?i:A.h9(i,t.H),$async$am)
case 10:s=11
return A.j(o.bf(),$async$am)
case 11:l.$1("commitLocalOutput")
s=12
return A.j(A.J(A.p(n.close()),t.X),$async$am)
case 12:o.d=null
o.e=!0
m=null
q=14
e=A
s=17
return A.j(A.J(A.p(k.getFile()),j),$async$am)
case 17:m=e.A(a1.size)
o.c.e=m
q=5
s=16
break
case 14:q=13
g=p.pop()
s=16
break
case 13:s=5
break
case 16:e=m!=null
if(e){s=18
break}else a1=e
s=19
break
case 18:e=m
s=20
return A.j(a.Z(0),$async$am)
case 20:a1=e!==a1
case 19:if(a1)throw A.b(B.aP)
q=1
s=7
break
case 5:q=4
f=p.pop()
if(!o.e)o.c.e=null
s=21
return A.j(o.bq(),$async$am)
case 21:throw f
s=7
break
case 4:s=1
break
case 7:return A.v(null,r)
case 1:return A.u(p.at(-1),r)}})
return A.w($async$am,r)},
bq(){var s=0,r=A.x(t.H),q,p=2,o=[],n=this,m,l,k
var $async$bq=A.y(function(a,b){if(a===1){o.push(b)
s=p}for(;;)switch(s){case 0:l=n.d
n.d=null
if(l==null||n.e){s=1
break}p=4
s=7
return A.j(A.J(A.p(l.abort()),t.X),$async$bq)
case 7:p=2
s=6
break
case 4:p=3
k=o.pop()
s=6
break
case 3:s=2
break
case 6:case 1:return A.v(q,r)
case 2:return A.u(o.at(-1),r)}})
return A.w($async$bq,r)}}
A.hP.prototype={
$2(a,b){return this.fS(a,b)},
fS(a,b){var s=0,r=A.x(t.H),q=this,p,o
var $async$$2=A.y(function(c,d){if(c===1)return A.u(d,r)
for(;;)switch(s){case 0:A.an(q.b)
p=q.a
p.b.$1("writeLocalOutput")
p=p.c
o=b.length
p.iW(a,o)
s=2
return A.j(A.J(A.p(q.c.write({type:"write",position:a,data:b})),t.X),$async$$2)
case 2:p.a+=o
return A.v(null,r)}})
return A.w($async$$2,r)},
$S:34}
A.hQ.prototype={
bp(a,b){var s,r,q,p,o,n,m,l
for(s=this.e,r=s.length,q=0;q<r;++q){p=s[q]
if(p.a!==a)continue
for(o=p.b,n=o.length,m=0;m<n;++m){l=o[m]
if(l.a===b)return l.d}}return null},
gaW(){var s=this.bp("manifest","package")
s=s==null?null:J.bT(s)
return s==null?"":s},
gdX(){var s=A.eF(this.bp("manifest","versionCode"))
return s==null?0:s},
gcu(){var s=A.eF(this.bp("uses-sdk","minSdkVersion"))
return s==null?1:s},
gcm(){var s=this.bp("application","extractNativeLibs")
if(s==null)return null
if(!A.cM(s))throw A.b(B.cG)
return s!==0},
gbr(){var s=this.bp("application","name"),r=s==null?null:J.bT(s)
if(r==null)r=""
if(B.e.ac(r,"."))return this.gaW()+r
if(r.length!==0&&!B.e.G(r,"."))return this.gaW()+"."+r
return r},
jT(a){var s,r,q,p,o,n,m,l,k,j,i,h=this,g="com.talkweb.securitypay.HookApplication"
if(h.gbr()===g)return new Uint8Array(A.T(h.a))
if(a.length===0||h.gbr()!==a)throw A.b(B.bl)
s=h.e
r=A.M(s)
q=new A.ae(s,r.h("t(1)").a(new A.hT()),r.h("ae<1>")).gak(0).b
p=A.M(q)
o=new A.ae(q,p.h("t(1)").a(new A.hU()),p.h("ae<1>")).gak(0)
if(o.b!==3)throw A.b(B.cj)
n=o.c
q=r.h("dO<1,+(ai,ah)>")
p=q.h("ae<l.E>")
m=A.aT(new A.ae(new A.dO(s,r.h("l<+(ai,ah)>(1)").a(new A.hV()),q),q.h("t(l.E)").a(new A.hW(n)),p),p.h("l.E"))
if(m.length!==1)throw A.b(B.bY)
s=A.aT(h.d,t.N)
B.b.i(s,n,g)
r=h.a
q=h.b
p=q+h.c
l=A.pU(A.E(r,q,p),s)
k=new A.cA(A.i([],t.a))
k.k(0,A.E(r,0,q))
k.k(0,l)
k.k(0,A.E(r,p,null))
j=k.bP()
s=A.k(j,0,null)
s.$flags&2&&A.c(s,11)
s.setUint32(4,j.length,!0)
i=A.lF(j)
if(i.gaW()!==h.gaW()||i.gdX()!==h.gdX()||i.gcu()!==h.gcu()||i.gcm()!=h.gcm()||i.gbr()!==g)throw A.b(B.d4)
return j}}
A.hT.prototype={
$1(a){return t.aW.a(a).a==="application"},
$S:35}
A.hU.prototype={
$1(a){return t.fv.a(a).a==="name"},
$S:36}
A.hV.prototype={
$1(a){var s,r
t.aW.a(a)
s=a.b
r=A.M(s)
return new A.aC(s,r.h("+(ai,ah)(1)").a(new A.hS(a)),r.h("aC<1,+(ai,ah)>"))},
$S:37}
A.hS.prototype={
$1(a){return new A.a2(this.a,t.fv.a(a))},
$S:38}
A.hW.prototype={
$1(a){var s=t.bz.a(a).b
return s.b===3&&s.c===this.a},
$S:39}
A.hR.prototype={
$1(a){var s,r,q,p,o=this,n=o.b,m=o.d,l=o.e,k=A.n7(m,o.a+n.getUint32(o.c+a*4,!0),l),j=k.b
if(l){s=A.n7(m,j,!0)
j=s.b
n=j+s.a
l=m.length
if(n<l){if(!(n<l))return A.a(m,n)
l=m[n]!==0}else l=!0
if(l)throw A.b(B.cY)
return B.R.bK(A.E(m,j,n))}r=k.a
l=j+r*2
if(l+2>m.length||n.getUint16(l,!0)!==0)throw A.b(B.cl)
q=J.cX(r,t.S)
for(p=0;p<r;++p)q[p]=n.getUint16(j+p*2,!0)
return A.bL(q,0,null)},
$S:20}
A.ai.prototype={}
A.ah.prototype={}
A.hX.prototype={}
A.dx.prototype={}
A.cI.prototype={
gj(a){return this.c}}
A.jQ.prototype={
hf(a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=d.a,b=c.length,a=!0
if(b>=52)if(A.b6(c,0,A.ce("7f454c46"))){if(5>=b)return A.a(c,5)
if(c[5]===1){if(6>=b)return A.a(c,6)
a=c[6]!==1}}if(a)d.a8()
if(4>=b)return A.a(c,4)
s=c[4]
if(s!==1&&s!==2)d.a8()
d.d!==$&&A.dr()
c=d.d=s===2
if(b<(c?64:52)||d.M(16)!==3||d.p(20)!==1)d.a8()
r=d.M(18)
b=d.c
if(b==="arm64-v8a")a=!c||r!==183
else a=!1
if(!a){if(b==="armeabi-v7a")a=c||r!==40
else a=!1
a=a||!B.b.G(A.i(["arm64-v8a","armeabi-v7a"],t.s),b)}else a=!0
if(a)throw A.b(A.b1("unsupportedApk","Native ABI mismatch: "+b,null))
q=c?d.bQ(32):d.p(28)
p=d.M(c?54:42)
o=d.M(c?56:44)
if(p!==(c?56:32)||o===0||o>128)d.a8()
d.a3(q,p*o)
for(b=d.f,a=d.b,n=d.e,m=0;m<o;++m){l=q+m*p
d.a3(l,4)
k=a.getUint32(l,!0)
if(c)j=d.bQ(l+8)
else{i=l+4
d.a3(i,4)
j=a.getUint32(i,!0)}if(c)h=d.bQ(l+16)
else{i=l+8
d.a3(i,4)
h=a.getUint32(i,!0)}if(c)g=d.bQ(l+32)
else{i=l+16
d.a3(i,4)
g=a.getUint32(i,!0)}if(c)f=d.bQ(l+40)
else{i=l+20
d.a3(i,4)
f=a.getUint32(i,!0)}i=l+(c?4:24)
d.a3(i,4)
e=a.getUint32(i,!0)
i=k===1
if(!i&&k!==4&&k!==1685382480&&k!==1879048193)continue
d.a3(j,g)
if(i){if(g>f)d.a8()
B.b.k(n,new A.df([j,h,g,e]))}else if(k===4)d.ic(j,g)
else B.b.k(b,new A.df([k,j,h,g]))}if(n.length===0)d.a8()},
a8(){return A.d(A.b1("invalidApk","Invalid ELF: "+this.c,null))},
a3(a,b){var s=!0
if(a>=0){s=this.a.length
s=a>s||b>s-a}if(s)this.a8()},
M(a){this.a3(a,2)
return this.b.getUint16(a,!0)},
p(a){this.a3(a,4)
return this.b.getUint32(a,!0)},
bQ(a){var s=this.p(a),r=this.p(a+4)
if(r>2097151)this.a8()
return r*4294967296+s},
ic(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=a+b
for(s=f.b,r=f.a,q=r.length,p=a;p<e;p=i){if(e-p<12)f.a8()
f.a3(p,4)
o=s.getUint32(p,!0)
n=p+4
f.a3(n,4)
m=s.getUint32(n,!0)
n=p+8
f.a3(n,4)
l=s.getUint32(n,!0)
k=p+12
j=k+B.a.q(o+3,4)*4
i=j+B.a.q(m+3,4)*4
if(i>e||i<=p)f.a8()
if(l===3&&o===4&&A.b6(r,k,A.ce("474e5500"))){if(m===0||m>64)f.a8()
n=new Uint8Array(r.subarray(j,A.mm(j,j+m,q)))
h=A.aM(n)
g=new A.aC(n,h.h("m(z.E)").a(new A.jR()),h.h("aC<z.E,m>")).bx(0)
n=f.r
if(n.length!==0&&n!==g)f.a8()
f.r=g}}},
cl(a,b){return B.b.bI(this.e,new A.jS(a,b))},
ca(a){var s,r,q,p,o
for(s=this.e,r=s.length,q=0;q<r;++q){p=s[q].a
o=p[0]
if(a>=o&&a<o+p[2])return p[1]+a-o}return null},
dP(a,b){var s,r,q,p,o,n,m=A.i([],t.t)
for(s=this.e,r=s.length,q=b>=0,p=0;p<s.length;s.length===r||(0,A.W)(s),++p){o=s[p].a
n=o[1]
if(a>=n&&q&&a-n<=o[2]-b)B.b.k(m,o[0]+a-n)}return m.length===1?B.b.gak(m):null}}
A.jR.prototype={
$1(a){return B.e.dQ(B.a.ah(A.A(a),16),2,"0")},
$S:20}
A.jS.prototype={
$1(a){var s=this.a,r=t.fC.a(a).a,q=r[0]
return s>=q&&s+this.b<=q+r[2]&&(r[3]&1)!==0},
$S:21}
A.jV.prototype={
hg(a){var s,r,q,p,o,n=this,m=n.a,l=m.d
l===$&&A.e()
s=l?1685382480:1879048193
r=m.f
q=A.M(r)
p=q.h("ae<1>")
o=A.aT(new A.ae(r,q.h("t(1)").a(new A.jW(s)),p),p.h("l.E"))
if(o.length!==1)A.cP("Missing or ambiguous unwind index")
r=B.b.gak(o).a
q=r[2]
n.b!==$&&A.dr()
n.b=q
if(l){if(r[3]<12||m.p(r[1])!==990059265)A.cP("Unsupported EH index encoding")
l=m.p(r[1]+8)
n.d!==$&&A.dr()
n.d=l
if(l<2||l>B.a.q(r[3]-12,8))m.a8()
m=r[1]
n.c!==$&&A.dr()
n.c=m+12}else{l=r[3]
if(B.a.A(l,8)!==0||l<16)m.a8()
m=B.a.q(r[3],8)
n.d!==$&&A.dr()
n.d=m
r=r[1]
n.c!==$&&A.dr()
n.c=r}},
bW(a){var s,r,q,p,o,n=this
if(a>=0){s=n.d
s===$&&A.e()
s=a>=s}else s=!0
if(s)n.a.a8()
s=n.c
s===$&&A.e()
r=a*8
q=s+r
s=n.a
p=s.d
p===$&&A.e()
o=n.b
if(p){o===$&&A.e()
s=o+A.oC(s.p(q),32)}else{o===$&&A.e()
s=o+r+A.oC(s.p(q)&2147483647,31)}return s},
j2(a){var s,r,q,p=this.d
p===$&&A.e()
for(s=p,r=0;r<s;){q=B.a.q(r+s,2)
if(this.bW(q)<=a)r=q+1
else s=q}return r-1},
fm(a){var s,r,q,p,o,n=this
if(a>=0){s=n.d
s===$&&A.e()
s=a>=s-1}else s=!0
if(s)return null
r=n.bW(a)
q=n.bW(a+1)
if(q<=r||q-r>65536)return null
s=n.a
p=q-r
o=s.dP(r,p)
if(o==null||!s.cl(o,p))return null
return new A.a2(o,o+q-r)}}
A.jW.prototype={
$1(a){return t.fC.a(a).a[0]===this.a},
$S:21}
A.kR.prototype={
$1(a){return a>>>11>=29?4:2},
$S:6}
A.bj.prototype={
d4(a){var s,r,q,p,o=this.a,n=o.length
for(s=n,r=0;r<s;){q=r+B.a.q(s-r,2)
if(!(q>=0&&q<n))return A.a(o,q)
p=o[q]
if(p.a+p.b<=a)r=q+1
else s=q}return r},
f1(a){var s,r,q,p,o,n,m,l=this,k=l.a
if(k.length!==0){s=B.b.gby(k)
s=a.a>=s.a+s.b}else s=!0
if(s)B.b.k(k,a)
else{s=a.a
r=l.d4(s)
q=k.length
p=s+a.b
o=r
for(;;){if(o<q){if(!(o>=0))return A.a(k,o)
n=k[o].a<p}else n=!1
if(!n)break;++o}q=A.i([],t.aK)
n=r<o
if(n){if(!(r>=0&&r<k.length))return A.a(k,r)
m=k[r].a<s}else m=!1
if(m){if(!(r>=0&&r<k.length))return A.a(k,r)
m=k[r]
q.push(m.cK(0,m.a,s))}q.push(a)
if(n){s=o-1
if(!(s>=0&&s<k.length))return A.a(k,s)
s=k[s]
s=s.a+s.b>p}else s=!1
if(s){s=o-1
if(!(s>=0&&s<k.length))return A.a(k,s)
s=k[s]
q.push(s.cK(0,p,s.a+s.b))}B.b.cC(k,r,o,q)}l.b=Math.max(l.b,a.a+a.b);++l.c},
eY(a,b){var s,r,q,p,o
t.eb.a(b)
if(!b.k(0,this))return!1
for(s=this.a,r=s.length,q=0;q<s.length;s.length===r||(0,A.W)(s),++q){p=s[q].d
if(p!==a)o=p instanceof A.bj&&p.eY(a,b)
else o=!0
if(o)return!0}return!1},
aw(a,b){var s=0,r=A.x(t.H),q,p=this,o
var $async$aw=A.y(function(c,d){if(c===1)return A.u(d,r)
for(;;)switch(s){case 0:if(p.d)A.d(A.O("APK plan is closed"))
if(p.e)A.d(A.O("APK plan is being streamed"))
o=b.length
A.eV(a,o)
if(o===0){s=1
break}p.f1(A.o5(a,new Uint8Array(A.T(b))))
case 1:return A.v(q,r)}})
return A.w($async$aw,r)},
ce(a,b,c,d){var s=0,r=A.x(t.H),q,p=this,o
var $async$ce=A.y(function(e,f){if(e===1)return A.u(f,r)
for(;;)switch(s){case 0:if(p.d)A.d(A.O("APK plan is closed"))
if(p.e)A.d(A.O("APK plan is being streamed"))
A.eV(c,b)
A.eV(d,b)
if(a!==p)o=a instanceof A.bj&&a.eY(p,new A.ep(t.di))
else o=!0
if(o)throw A.b(A.K("APK plan cannot reference itself",null))
s=3
return A.j(a.Z(0),$async$ce)
case 3:o=f
if(typeof o!=="number"){q=A.b_(o)
s=1
break}if(c+b>o)throw A.b(B.cC)
if(p.d)A.d(A.O("APK plan is closed"))
if(p.e)A.d(A.O("APK plan is being streamed"))
if(b!==0)p.f1(new A.dg(d,b,null,a,c))
case 1:return A.v(q,r)}})
return A.w($async$ce,r)},
Z(a){var s=0,r=A.x(t.S),q,p=this
var $async$Z=A.y(function(b,c){if(b===1)return A.u(c,r)
for(;;)switch(s){case 0:if(p.d)A.d(A.O("APK plan is closed"))
q=p.b
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$Z,r)},
ab(a2,a3){var s=0,r=A.x(t.p),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1
var $async$ab=A.y(function(a4,a5){if(a4===1)return A.u(a5,r)
for(;;)switch(s){case 0:if(p.d)A.d(A.O("APK plan is closed"))
A.eV(a2,a3)
o=p.b
if(a2>=o||a3===0){q=new Uint8Array(0)
s=1
break}n=Math.min(a3,o-a2)
m=p.c
l=new Uint8Array(n)
k=a2+n
j=p.d4(a2),o=p.a,i=t.p
case 3:if(!(h=o.length,j<h)){s=5
break}if(!(j>=0)){q=A.a(o,j)
s=1
break}g=o[j]
h=g.a
if(h>=k){s=5
break}f=Math.max(a2,h)
e=Math.min(k,h+g.b)
d=g.c
s=i.b(d)?6:8
break
case 6:B.d.F(l,f-a2,e-a2,d,f-h)
s=7
break
case 8:c=g.d,b=g.e,a=f
case 9:if(!(a<e)){s=11
break}n=Math.min(1048576,e-a)
c.toString
s=12
return A.j(A.aH(c,b+a-h,n),$async$ab)
case 12:a0=a5
if(p.d)A.d(A.O("APK plan is closed"))
if(m!==p.c)throw A.b(A.O("APK plan changed during read"))
a1=a-a2
B.d.H(l,a1,a1+n,a0)
case 10:a+=1048576
s=9
break
case 11:case 7:case 4:++j
s=3
break
case 5:q=l
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$ab,r)},
aZ(a,b){var s=0,r=A.x(t.H),q,p=this,o,n,m,l
var $async$aZ=A.y(function(c,d){if(c===1)return A.u(d,r)
for(;;)switch(s){case 0:if(p.d)A.d(A.O("APK plan is closed"))
if(p.e)A.d(A.O("APK plan is being streamed"))
A.eV(b,0)
if(b<p.b){o=p.d4(b)
n=p.a
m=n.length
if(o<m){if(!(o>=0)){q=A.a(n,o)
s=1
break}l=n[o].a<b}else l=!1
if(l){if(!(o>=0&&o<m)){q=A.a(n,o)
s=1
break}m=n[o]
B.b.i(n,o,m.cK(0,m.a,b))
B.b.fK(n,o+1,n.length)}else B.b.fK(n,o,m)}p.b=b;++p.c
case 1:return A.v(q,r)}})
return A.w($async$aZ,r)},
S(){var s=0,r=A.x(t.H),q,p=this
var $async$S=A.y(function(a,b){if(a===1)return A.u(b,r)
for(;;)switch(s){case 0:if(p.d)A.d(A.O("APK plan is closed"))
q=null
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$S,r)},
bA(a,b,c){return this.h4(t.eT.a(a),t.e.a(b),t.k.a(c))},
h4(a,b,c){var s=0,r=A.x(t.H),q,p=2,o=[],n=[],m=this,l,k,j,i,h
var $async$bA=A.y(function(d,e){if(d===1){o.push(e)
s=p}for(;;)switch(s){case 0:if(m.d)A.d(A.O("APK plan is closed"))
if(m.e)A.d(A.O("APK plan is being streamed"))
m.e=!0
p=3
A.an(b)
l=0
case 6:j=l
i=m.b
if(typeof j!=="number"){q=j.aH()
n=[1]
s=4
break}if(!(j<i)){s=7
break}j=b.$0()
if(j==null?!1:j)A.d(B.k)
j=l
i=m.b
h=l
if(typeof h!=="number"){q=A.b_(h)
n=[1]
s=4
break}s=8
return A.j(m.ab(j,Math.min(1048576,i-h)),$async$bA)
case 8:k=e
j=b.$0()
if(j==null?!1:j)A.d(B.k)
s=9
return A.j(a.$2(l,k),$async$bA)
case 9:j=b.$0()
if(j==null?!1:j)A.d(B.k)
j=l
i=J.a6(k)
if(typeof j!=="number"){q=j.v()
n=[1]
s=4
break}c.$2((j+i)/m.b,"writingApk")
j=l
if(typeof j!=="number"){q=j.v()
n=[1]
s=4
break}l=j+1048576
s=6
break
case 7:c.$2(1,"writingApk")
n.push(5)
s=4
break
case 3:n=[2]
case 4:p=2
m.e=!1
s=n.pop()
break
case 5:case 1:return A.v(q,r)
case 2:return A.u(o.at(-1),r)}})
return A.w($async$bA,r)},
a1(){var s=0,r=A.x(t.H),q,p=this
var $async$a1=A.y(function(a,b){if(a===1)return A.u(b,r)
for(;;)switch(s){case 0:if(p.d){s=1
break}if(p.e)A.d(A.O("APK plan is being streamed"))
B.b.bJ(p.a)
p.b=0
p.d=!0
case 1:return A.v(q,r)}})
return A.w($async$a1,r)},
$icT:1,
$ilE:1}
A.dg.prototype={
cK(a,b,c){var s=this,r=s.c,q=s.a
return r==null?new A.dg(b,c-b,null,s.d,s.e+b-q):A.o5(b,A.E(r,b-q,c-q))},
gj(a){return this.b}}
A.hI.prototype={}
A.lm.prototype={
$1(a){return t.v.a(a).gfz()},
$S:10}
A.ln.prototype={
$1(a){return B.e.bB(t.v.a(a).a,16)},
$S:44}
A.lr.prototype={
$1(a){return t.v.a(a).gfz()},
$S:10}
A.kS.prototype={
$1(a){var s,r
t.v.a(a)
s=this.a.a
r=this.b.t(0,a)
r.toString
return!A.u6(s,a,r)},
$S:10}
A.kT.prototype={
$2(a,b){var s=t.v
return B.a.J(s.a(a).c,s.a(b).c)},
$S:22}
A.jD.prototype={}
A.jE.prototype={
$2(a,b){var s=t.x
return B.a.J(s.a(a).c,s.a(b).c)},
$S:46}
A.jF.prototype={
$1(a){return t.x.a(a).a.toUpperCase()==="PACKAGES"},
$S:47}
A.jG.prototype={
$2(a,b){var s=t.v
return B.a.J(s.a(a).c,s.a(b).c)},
$S:22}
A.aX.prototype={
gj(a){return this.d}}
A.aW.prototype={
gfz(){var s=this.a.toUpperCase()
return B.e.ac(s,"PACKAGES/LEVELS/")&&B.e.b7(s,".RTON")&&!B.e.G(B.e.bB(s,16),"/")}}
A.dz.prototype={
aF(){var s,r,q,p,o=this.b,n=o.a.ah(0,16)
o=o.b.ah(0,16)
s=this.a
r=s.b.ah(0,16)
q=s.c.ah(0,16)
s=s.d.ah(0,16)
p=t.bB.h("ay.S").a(this.c)
return A.cs(["version",1,"n",n,"e",o,"d",r,"p",q,"q",s,"certificateDer",B.aU.gdF().I(p)],t.N,t.K)}}
A.hY.prototype={
$1(a){var s,r=this.a.t(0,a),q=!0
if(typeof r=="string"){s=r.length
if(s!==0)if(s<=1024){q=A.aJ("^[0-9a-fA-F]+$",!0)
q=!q.b.test(r)}}if(q)throw A.b(B.d0)
return A.nZ(r,16)},
$S:48}
A.h6.prototype={
fo(){var s,r,q,p=A.i([],t.cO),o=this.d
for(s=this.e,r=this.a;o<s;){q=A.ow(r,o,s)
B.b.k(p,q)
o=q.e}return p}}
A.lv.prototype={
$1(a){var s,r,q=this,p=A.iB(),o=a.length,n=A.I(A.i([A.i([165],t.t),A.ak(o)],t.q))
p.ap(n,0,n.length)
p.ap(a,0,o)
s=new Uint8Array(32)
p.cg(s,0)
q.b.ap(s,0,32)
o=q.a.a+=o
r=q.d
o=r===0?1:o/r
q.c.$2(o,"\u8ba1\u7b97 APK \u7b7e\u540d\u6458\u8981")},
$S:49}
A.eW.prototype={}
A.bV.prototype={
l(a){return"ApkStorageAccessException("+this.b+", "+this.a+", OS null)"}}
A.eU.prototype={
iW(a,b){var s=this
s.b=a
s.c=b
s.d=a+b
s.f=null},
gjb(){var s=this,r=null,q=s.a,p=s.b,o=s.c,n=s.d
return A.eT(r,r,r,q,s.e,r,r,r,r,r,r,r,r,r,r,n,r,r,r,r,r,r,r,r,r,s.f,o,p)}}
A.dv.prototype={
Z(a){var s=0,r=A.x(t.S),q,p=this
var $async$Z=A.y(function(b,c){if(b===1)return A.u(c,r)
for(;;)switch(s){case 0:q=A.A(p.a.size)
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$Z,r)},
ab(a,b){var s=0,r=A.x(t.p),q,p=this,o,n,m,l,k,j,i,h,g,f
var $async$ab=A.y(function(c,d){if(c===1)return A.u(d,r)
for(;;)switch(s){case 0:p.b.$1("readSource")
if(a<0||b<0||a>A.A(p.a.size))throw A.b(B.ak)
o=p.a
n=Math.min(b,A.A(o.size)-a)
m=new Uint8Array(n)
l=t.h,k=0
case 3:if(!(k<n)){s=5
break}j=Math.min(1048576,n-k)
i=a+k
s=6
return A.j(A.J(A.p(A.p(o.slice(i,i+j)).arrayBuffer()),l),$async$ab)
case 6:h=d
g=new Uint8Array(h,0)
if(g.length!==j)throw A.b(B.bk)
f=k+j
B.d.H(m,k,f,g)
case 4:k=f
s=3
break
case 5:q=m
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$ab,r)},
$icT:1}
A.dy.prototype={
Z(a){var s=0,r=A.x(t.S),q,p=this
var $async$Z=A.y(function(b,c){if(b===1)return A.u(c,r)
for(;;)switch(s){case 0:p.b.$1("readOutputSize")
q=A.A(p.a.getSize())
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$Z,r)},
ab(a,b){var s=0,r=A.x(t.p),q,p=this,o,n,m,l,k
var $async$ab=A.y(function(c,d){if(c===1)return A.u(d,r)
for(;;)switch(s){case 0:p.b.$1("readOutput")
if(a<0||b<0)throw A.b(B.ak)
o=p.a
n=Math.min(b,Math.max(0,A.A(o.getSize())-a))
m=new Uint8Array(n)
for(l=0;l<n;){k=A.A(o.read(A.E(m,l,Math.min(l+1048576,n)),{at:a+l}))
if(k<=0)throw A.b(B.cc)
l+=k}q=m
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$ab,r)},
aw(a,b){var s=0,r=A.x(t.H),q=this,p,o,n,m,l,k,j,i
var $async$aw=A.y(function(c,d){if(c===1)return A.u(d,r)
for(;;)switch(s){case 0:q.b.$1("writeOutput")
if(a<0)throw A.b(B.c0)
for(p=b.length,o=q.c,n=q.a,m=0;m<p;){l=A.E(b,m,Math.min(m+1048576,p))
k=o.b=a+m
j=o.c=l.length
o.d=k+j
o.f=null
i=A.A(n.write(l,{at:k}))
if(i<=0||i>j)throw A.b(A.O("OPFS write made no progress"))
o.a+=i
m+=i}return A.v(null,r)}})
return A.w($async$aw,r)},
aZ(a,b){var s=0,r=A.x(t.H),q=this,p
var $async$aZ=A.y(function(c,d){if(c===1)return A.u(d,r)
for(;;)switch(s){case 0:q.b.$1("truncateOutput")
p=q.c
p.d=p.c=p.b=null
p.f=b
q.a.truncate(b)
return A.v(null,r)}})
return A.w($async$aZ,r)},
S(){var s=0,r=A.x(t.H),q=this
var $async$S=A.y(function(a,b){if(a===1)return A.u(b,r)
for(;;)switch(s){case 0:q.b.$1("flushOutput")
q.a.flush()
return A.v(null,r)}})
return A.w($async$S,r)},
a1(){var s=0,r=A.x(t.H),q,p=this
var $async$a1=A.y(function(a,b){if(a===1)return A.u(b,r)
for(;;)switch(s){case 0:if(p.d){s=1
break}p.d=!0
p.b.$1("closeOutput")
p.a.close()
case 1:return A.v(q,r)}})
return A.w($async$a1,r)},
iZ(){var s
try{this.c.e=A.A(this.a.getSize())}catch(s){this.c.e=null}},
$icT:1,
$ilE:1}
A.em.prototype={
aF(){return A.cs(["source",this.a,"nextIndex",this.b],t.N,t.K)}}
A.dA.prototype={
gaX(){var s,r=this.a
if(r==null||this.b==null)r=null
else{s=this.b
s.toString
s=Math.max(0,r-s)
r=s}return r}}
A.eY.prototype={}
A.ax.prototype={}
A.kB.prototype={
$1(a){return A.A(a)===0},
$S:9}
A.dc.prototype={}
A.eX.prototype={
ba(a){var s=0,r=A.x(t.fF),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d
var $async$ba=A.y(function(b,c){if(b===1)return A.u(c,r)
for(;;)switch(s){case 0:f=p.a
e=a.w
s=3
return A.j(A.aH(f,e,30),$async$ba)
case 3:d=c
if(A.k(d,0,null).getUint32(0,!0)!==67324752||A.k(d,0,null).getUint16(8,!0)!==a.e||A.k(d,0,null).getUint16(6,!0)!==a.x)throw A.b(A.C("ZIP local header mismatch: "+a.a,null,null))
o=A.k(d,0,null).getUint16(26,!0)
e+=30
s=4
return A.j(A.aH(f,e,o+A.k(d,0,null).getUint16(28,!0)),$async$ba)
case 4:n=c
m=a.r
if(o!==m.length||!A.u5(A.E(n,0,o),m))throw A.b(A.C("ZIP local name mismatch: "+a.a,null,null))
A.ok(A.E(n,o,null))
if(A.k(d,0,null).getUint32(18,!0)===4294967295||A.k(d,0,null).getUint32(22,!0)===4294967295)throw A.b(B.cB)
m=n.length
l=e+m
e=a.c
k=l+e
j=p.b.f
if(k>j)throw A.b(B.cx)
s=(a.x&8)!==0?5:7
break
case 5:s=8
return A.j(A.aH(f,k,Math.min(16,j-k)),$async$ba)
case 8:i=c
f=new A.hZ(i,a)
h=i.length>=16&&A.k(i,0,null).getUint32(0,!0)===134695760&&f.$1(4)
if(!h&&!f.$1(0))throw A.b(A.C("ZIP data descriptor mismatch: "+a.a,null,null))
k+=h?16:12
s=6
break
case 7:if(A.k(d,0,null).getUint32(14,!0)!==a.d||A.k(d,0,null).getUint32(18,!0)!==e||A.k(d,0,null).getUint32(22,!0)!==a.b)throw A.b(A.C("ZIP local size or CRC mismatch: "+a.a,null,null))
case 6:f=30+m
g=new Uint8Array(f)
B.d.H(g,0,30,d)
B.d.H(g,30,f,n)
q=new A.dc(g,l,k)
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$ba,r)},
af(a,b){var s=0,r=A.x(t.p),q,p=this,o,n,m,l,k,j,i,h,g
var $async$af=A.y(function(c,d){if(c===1)return A.u(d,r)
for(;;)switch(s){case 0:i=p.d.t(0,a)
if(i==null)throw A.b(A.C("APK entry not found: "+a,null,null))
if(i.b>b||i.c>b+1048576)throw A.b(A.C("APK entry exceeds the read limit: "+a,null,null))
h=A
g=p.a
s=4
return A.j(p.ba(i),$async$af)
case 4:s=3
return A.j(h.aH(g,d.b,i.c),$async$af)
case 3:o=d
n=i.e
if(n===0)m=o
else if(n===8){n=i.b
l=Math.min(n,32768)
k=new A.h3(n,new Uint8Array(l),B.n)
n=A.dQ(o,B.n,null,null)
j=new A.fl(n,k,!0)
j.eG()
if(!j.f)throw A.b(A.C("Truncated deflate entry: "+a,null,null))
m=k.b_()}else throw A.b(A.C("Unsupported ZIP compression: "+n,null,null))
if(m.length!==i.b||A.mz(m,0)!==i.d)throw A.b(A.C("APK entry size or CRC mismatch: "+a,null,null))
q=m
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$af,r)},
jI(a){return this.af(a,67108864)},
aD(a,b,c,d){t.aH.a(b)
t.k.a(d)
return this.jM(a,b,t.e.a(c),d)},
jM(a2,a3,a4,a5){var s=0,r=A.x(t.H),q=this,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1
var $async$aD=A.y(function(a6,a7){if(a6===1)return A.u(a7,r)
for(;;)switch(s){case 0:a1={}
if(a2===q.a)throw A.b(A.K("APK rewrite requires a separate output file",null))
p=A.nt(a3,t.N,t.p)
for(o=A.q(p),n=new A.bE(p,p.r,p.e,o.h("bE<1>")),m=t.s;n.u();){l=n.d
if(l.length===0||B.e.G(l,"\x00")||B.e.ac(l,"/")||B.e.G(l,"\\")||B.b.G(A.i(l.split("/"),m),".."))throw A.b(A.C("Invalid replacement APK path: "+l,null,null))
if(B.aD.G(0,l)||A.oR(l))throw A.b(A.C("Conflicting APK replacement: "+l,null,null))
l=p.t(0,l).length
if(l>=4294967295)A.d(B.ag)}k=A.i([],t.a)
a1.a=a1.b=0
n=q.c
m=t.S
l=B.b.bw(n,0,new A.i_(),m)
j=new A.dZ(p,o.h("dZ<2>")).bw(0,0,new A.i0(),m)
s=2
return A.j(a2.aZ(0,0),$async$aD)
case 2:i=new A.i4(a1,q,a4,a2,new A.i3(a1,a5,l+j),k)
h=A.i(n.slice(0),A.M(n))
B.b.bh(h,new A.i1())
n=h.length,g=0,f=0
case 3:if(!(f<h.length)){s=5
break}e=h[f]
l=a4.$0()
if(l==null?!1:l)A.d(B.k)
s=6
return A.j(q.ba(e),$async$aD)
case 6:d=a7
if(e.w<g)throw A.b(B.c4)
g=d.c
l=e.a
if(B.aD.G(0,l)||A.oR(l)){a1.a=a1.a+e.c
s=4
break}c=p.fJ(0,l)
if(c!=null)a1.a=a1.a+e.c
s=7
return A.j(i.$4(e,l,c,d),$async$aD)
case 7:case 4:h.length===n||(0,A.W)(h),++f
s=3
break
case 5:o=new A.a8(p,o.h("a8<1,2>")).gE(0)
case 8:if(!o.u()){s=9
break}c=o.d
s=10
return A.j(i.$4(null,c.a,c.b,null),$async$aD)
case 10:s=8
break
case 9:if(k.length>=65535)throw A.b(B.bJ)
b=a1.b
if(B.b.bw(k,0,new A.i2(),m)>67108864)throw A.b(B.bD)
o=k.length,f=0
case 11:if(!(f<k.length)){s=13
break}a=k[f]
n=a4.$0()
if(n==null?!1:n)A.d(B.k)
s=14
return A.j(a2.aw(a1.b,a),$async$aD)
case 14:a1.b=a1.b+a.length
case 12:k.length===o||(0,A.W)(k),++f
s=11
break
case 13:a0=new Uint8Array(A.T(q.b.e))
o=k.length
n=A.k(a0,0,null)
n.$flags&2&&A.c(n,10)
n.setUint16(8,o,!0)
o=k.length
n=A.k(a0,0,null)
n.$flags&2&&A.c(n,10)
n.setUint16(10,o,!0)
o=a1.b
n=A.k(a0,0,null)
n.$flags&2&&A.c(n,11)
n.setUint32(12,o-b,!0)
o=A.k(a0,0,null)
o.$flags&2&&A.c(o,11)
o.setUint32(16,b,!0)
o=a1.b
n=a0.length
A.mt(o+n)
s=15
return A.j(a2.aw(o,a0),$async$aD)
case 15:s=16
return A.j(a2.aZ(0,a1.b+n),$async$aD)
case 16:s=17
return A.j(a2.S(),$async$aD)
case 17:a5.$2(1,"APK \u91cd\u5efa\u5b8c\u6210")
return A.v(null,r)}})
return A.w($async$aD,r)}}
A.hZ.prototype={
$1(a){var s,r=this.a
if(r.length>=a+12){s=this.b
r=A.k(r,0,null).getUint32(a,!0)===s.d&&A.k(r,0,null).getUint32(a+4,!0)===s.c&&A.k(r,0,null).getUint32(a+8,!0)===s.b}else r=!1
return r},
$S:9}
A.i_.prototype={
$2(a,b){return A.A(a)+t.I.a(b).c},
$S:50}
A.i0.prototype={
$2(a,b){return A.A(a)+t.p.a(b).length},
$S:23}
A.i3.prototype={
$0(){var s=this.c
s=s===0?1:Math.min(1,this.a.a/s)
s=this.b.$2(s,"\u91cd\u5efa APK")
return s},
$S:0}
A.i4.prototype={
$4(b0,b1,b2,b3){var s=0,r=A.x(t.H),q=this,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9
var $async$$4=A.y(function(b4,b5){if(b4===1)return A.u(b5,r)
for(;;)switch(s){case 0:a9=q.c
A.an(a9)
p=b0==null
o=p?null:b0.r
if(o==null)o=new Uint8Array(A.T(B.o.I(b1)))
n=b2==null
m=n?null:b2.length
if(m==null)m=b0.b
l=n?null:b2.length
if(l==null)l=b0.c
k=!n
j=k?A.mz(b2,0):b0.d
i=k?0:b0.e
h=p?null:b0.x
if(h==null)h=2048
g=h&(k?4294967281:4294967287)
if(b3==null)f=new Uint8Array(0)
else f=A.ty(A.E(b3.a,30+o.length,null))
e=B.e.ac(b1,"lib/")&&B.e.b7(b1,".so")?16384:4
if(i===0&&B.a.A(q.a.b+30+o.length+f.length,e)!==0){h=f.length
d=B.a.A(e-B.a.A(q.a.b+30+o.length+h+6,e),e)
c=new Uint8Array(h+6+d)
B.d.H(c,0,h,f)
b=A.k(c,0,null)
b.$flags&2&&A.c(b,10)
b.setUint16(h,55605,!0)
b=A.k(c,0,null)
b.$flags&2&&A.c(b,10)
b.setUint16(h+2,2+d,!0)
b=A.k(c,0,null)
b.$flags&2&&A.c(b,10)
b.setUint16(h+4,e,!0)
f=c}h=o.length
if(h>65535||f.length>65535)throw A.b(B.cX)
b=q.a
a=f.length
A.mt(b.b+30+h+a+l)
a0=30+h
a1=a0+a
a2=new Uint8Array(a1)
a3=A.k(a2,0,null)
a3.$flags&2&&A.c(a3,11)
a3.setUint32(0,67324752,!0)
a3=A.k(a2,0,null)
a3.$flags&2&&A.c(a3,10)
a3.setUint16(4,20,!0)
a3=A.k(a2,0,null)
a3.$flags&2&&A.c(a3,10)
a3.setUint16(6,g,!0)
a3=A.k(a2,0,null)
a3.$flags&2&&A.c(a3,10)
a3.setUint16(8,i,!0)
if(!p)B.d.F(a2,10,14,b0.f,12)
a3=A.k(a2,0,null)
a3.$flags&2&&A.c(a3,11)
a3.setUint32(14,j,!0)
a3=A.k(a2,0,null)
a3.$flags&2&&A.c(a3,11)
a3.setUint32(18,l,!0)
a3=A.k(a2,0,null)
a3.$flags&2&&A.c(a3,11)
a3.setUint32(22,m,!0)
a3=A.k(a2,0,null)
a3.$flags&2&&A.c(a3,10)
a3.setUint16(26,h,!0)
a3=A.k(a2,0,null)
a3.$flags&2&&A.c(a3,10)
a3.setUint16(28,a,!0)
B.d.H(a2,30,a0,o)
B.d.H(a2,a0,a1,f)
a4=b.b
a0=q.d
s=2
return A.j(a0.aw(a4,a2),$async$$4)
case 2:a1=b.b+=a1
s=a0 instanceof A.bj?3:5
break
case 3:a9=n?q.b.a:new A.ev(b2)
s=6
return A.j(a0.ce(a9,l,n?b3.b:0,a1),$async$$4)
case 6:b.b+=l
b.a+=l
q.e.$0()
s=4
break
case 5:n=q.e,a=q.b.a,a5=0
case 7:if(!(a5<l)){s=9
break}a1=a9.$0()
if(a1==null?!1:a1)A.d(B.k)
a6=Math.min(1048576,l-a5)
s=k?10:12
break
case 10:b5=A.E(b2,a5,a5+a6)
s=11
break
case 12:s=13
return A.j(A.aH(a,b3.b+a5,a6),$async$$4)
case 13:case 11:a7=b5
s=14
return A.j(a0.aw(b.b,a7),$async$$4)
case 14:b.b+=a6
b.a+=a6
n.$0()
case 8:a5+=1048576
s=7
break
case 9:case 4:if(p)a8=new Uint8Array(46+h)
else a8=new Uint8Array(A.T(b0.f))
a9=A.k(a8,0,null)
a9.$flags&2&&A.c(a9,11)
a9.setUint32(0,33639248,!0)
if(p){a9=A.k(a8,0,null)
a9.$flags&2&&A.c(a9,10)
a9.setUint16(4,20,!0)
a9=A.k(a8,0,null)
a9.$flags&2&&A.c(a9,10)
a9.setUint16(28,h,!0)
B.d.H(a8,46,a8.length,o)}a9=A.k(a8,0,null)
a9.$flags&2&&A.c(a9,10)
a9.setUint16(6,20,!0)
a9=A.k(a8,0,null)
a9.$flags&2&&A.c(a9,10)
a9.setUint16(8,g,!0)
a9=A.k(a8,0,null)
a9.$flags&2&&A.c(a9,10)
a9.setUint16(10,i,!0)
a9=A.k(a8,0,null)
a9.$flags&2&&A.c(a9,11)
a9.setUint32(16,j,!0)
a9=A.k(a8,0,null)
a9.$flags&2&&A.c(a9,11)
a9.setUint32(20,l,!0)
a9=A.k(a8,0,null)
a9.$flags&2&&A.c(a9,11)
a9.setUint32(24,m,!0)
a9=A.k(a8,0,null)
a9.$flags&2&&A.c(a9,11)
a9.setUint32(42,a4,!0)
B.b.k(q.f,a8)
return A.v(null,r)}})
return A.w($async$$4,r)},
$S:52}
A.i1.prototype={
$2(a,b){var s=t.I
return B.a.J(s.a(a).w,s.a(b).w)},
$S:53}
A.i2.prototype={
$2(a,b){return A.A(a)+t.p.a(b).length},
$S:23}
A.ev.prototype={
Z(a){var s=0,r=A.x(t.S),q,p=this
var $async$Z=A.y(function(b,c){if(b===1)return A.u(c,r)
for(;;)switch(s){case 0:q=p.a.length
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$Z,r)},
ab(a,b){var s=0,r=A.x(t.p),q,p=this,o
var $async$ab=A.y(function(c,d){if(c===1)return A.u(d,r)
for(;;)switch(s){case 0:o=p.a
q=A.E(o,a,Math.min(o.length,a+b))
s=1
break
case 1:return A.v(q,r)}})
return A.w($async$ab,r)},
$icT:1}
A.h3.prototype={
bZ(a){if(this.b+a>this.e)throw A.b(A.O("Deflated APK entry exceeds its declared size"))},
K(a){this.bZ(1)
this.h8(a)},
b8(a,b){t.L.a(a)
this.bZ(b==null?a.length:b)
this.h9(a,b)},
aq(a){return this.b8(a,null)},
bS(a){this.bZ(a.gj(0))
this.ha(a)},
bR(a,b){this.bZ(b)
this.h7(a,b)}}
A.X.prototype={
l(a){var s=this.b
s=s==null?"":": "+s
return"ApkExportException("+this.a+s+")"}}
A.aP.prototype={
a4(a,b){var s,r,q,p,o,n,m
if(b==null)return!1
if(b instanceof A.aP){s=this.a
r=b.a
q=s.length
p=r.length
if(q!==p)return!1
for(o=0,n=0;n<q;++n){m=s[n]
if(!(n<p))return A.a(r,n)
o|=m^r[n]}return o===0}return!1},
gL(a){return A.nu(this.a)},
l(a){return A.bt(this.a)}}
A.co.prototype={$ibe:1}
A.fi.prototype={
I(a){var s,r
t.L.a(a)
s=new A.co()
r=this.b9(s).a
if(r.w)A.d(A.O("Hash.add() called after close()."))
r.r=r.r+a.length
r.bC(a)
r.a1()
r=s.a
r.toString
return r}}
A.fj.prototype={
bC(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
t.L.a(a)
s=g.e
r=g.d
q=r.length
if(g.c==null)g.c=J.eP(B.d.gR(r))
for(p=g.f,o=B.i===g.b,n=p.$flags|0,m=p.length,l=a.length,k=0;;s=0){j=s+l-k
if(j<q){B.d.F(r,s,j,a,k)
g.e=j
return}B.d.F(r,s,q,a,k)
k+=q-s
i=0
do{h=g.c.getUint32(i*4,o)
n&2&&A.c(p)
if(!(i<m))return A.a(p,i)
p[i]=h;++i}while(i<m)
g.dW(p)}},
a1(){var s,r,q,p,o,n,m,l,k,j,i=this
if(i.w)return
i.w=!0
s=i.r
if(s>1125899906842623)A.d(A.br("Hashing is unsupported for messages with more than 2^53 bits."))
r=i.d.byteLength
r=((s+1+8+r-1&-r)>>>0)-s
q=new Uint8Array(r)
if(0>=r)return A.a(q,0)
q[0]=128
p=s*8
o=r-8
n=J.eP(B.d.gR(q))
m=B.a.q(p,4294967296)
l=p>>>0
s=i.b
r=n.$flags|0
k=B.i===s
j=o+4
if(s===B.A){r&2&&A.c(n,11)
n.setUint32(o,m,k)
n.setUint32(j,l,k)}else{r&2&&A.c(n,11)
n.setUint32(o,l,k)
n.setUint32(j,m,k)}i.bC(q)
s=i.a
r=i.ht()
if(s.a!=null)A.d(A.O("add may only be called once."))
s.a=new A.aP(r)},
ht(){var s,r,q,p,o,n,m
if(this.b===$.mM())return J.hF(B.j.gR(this.gcf()))
s=this.gcf()
r=s.byteLength
q=new Uint8Array(r)
p=J.eP(B.d.gR(q))
for(r=s.length,o=p.$flags|0,n=0;n<r;++n){m=s[n]
o&2&&A.c(p,11)
p.setUint32(n*4,m,!1)}return q},
$ibe:1}
A.hf.prototype={
b9(a){var s,r,q
t.E.a(a)
s=new Uint32Array(4)
r=new Uint8Array(64)
q=new Uint32Array(16)
s[0]=1732584193
s[1]=4023233417
s[2]=2562383102
s[3]=271733878
return new A.da(new A.hg(s,a,B.i,r,q))}}
A.hg.prototype={
dW(a){var s,r,q,p,o,n={}
if(15>=a.length)return A.a(a,15)
s=this.y
n.a=s[3]
n.b=s[2]
n.c=s[1]
n.d=s[0]
n.e=n.f=0
r=new A.kf(n,a)
for(q=0;q<16;++q){p=n.c
n.f=(p&n.b|~p&n.a)>>>0
n.e=q
r.$1(q)}for(q=16;q<32;++q){p=n.a
n.f=(p&n.c|~p&n.b)>>>0
n.e=(5*q+1)%16
r.$1(q)}for(q=32;q<48;++q){n.f=(n.c^n.b^n.a)>>>0
n.e=(3*q+5)%16
r.$1(q)}for(q=48;q<64;++q){n.f=(n.b^(n.c|~n.a))>>>0
n.e=B.a.A(7*q,16)
r.$1(q)}p=n.d
o=s[0]
s.$flags&2&&A.c(s)
s[0]=p+o>>>0
s[1]=n.c+s[1]>>>0
s[2]=n.b+s[2]>>>0
s[3]=n.a+s[3]>>>0},
gcf(){return this.y}}
A.kf.prototype={
$1(a){var s,r,q,p,o,n,m=this.a,l=m.a
m.a=m.b
s=m.c
m.b=s
r=m.d
q=m.f
if(!(a<64))return A.a(B.aw,a)
p=B.aw[a]
o=this.b
n=m.e
if(!(n<o.length))return A.a(o,n)
m.c=s+A.vg((r+q>>>0)+(p+o[n]>>>0)>>>0,B.dx[a])>>>0
m.d=l},
$S:54}
A.hh.prototype={
b9(a){var s,r,q,p
t.E.a(a)
s=new Uint32Array(5)
r=new Uint32Array(80)
q=new Uint8Array(64)
p=new Uint32Array(16)
s[0]=1732584193
s[1]=4023233417
s[2]=2562383102
s[3]=271733878
s[4]=3285377520
return new A.da(new A.hi(s,r,a,B.A,q,p))}}
A.hi.prototype={
dW(a){var s,r,q,p,o,n,m,l=this.y,k=l[0],j=l[1],i=l[2],h=l[3],g=l[4]
for(s=this.z,r=s.$flags|0,q=a.length,p=0;p<80;++p,g=h,h=i,i=m,j=k,k=n){if(p<16){if(!(p<q))return A.a(a,p)
o=a[p]
r&2&&A.c(s)
s[p]=o}else{o=s[p-3]^s[p-8]^s[p-14]^s[p-16]
r&2&&A.c(s)
s[p]=(o<<1|o>>>31)>>>0}n=(((k<<5|k>>>27)>>>0)+g>>>0)+s[p]>>>0
if(p<20)n=(n+((j&i|~j&h)>>>0)>>>0)+1518500249>>>0
else if(p<40)n=(n+((j^i^h)>>>0)>>>0)+1859775393>>>0
else n=p<60?(n+((j&i|j&h|i&h)>>>0)>>>0)+2400959708>>>0:(n+((j^i^h)>>>0)>>>0)+3395469782>>>0
m=(j<<30|j>>>2)>>>0}s=l[0]
l.$flags&2&&A.c(l)
l[0]=k+s>>>0
l[1]=j+l[1]>>>0
l[2]=i+l[2]>>>0
l[3]=h+l[3]>>>0
l[4]=g+l[4]>>>0},
gcf(){return this.y}}
A.hj.prototype={
b9(a){var s,r,q
t.E.a(a)
s=new Uint32Array(A.T(A.i([1779033703,3144134277,1013904242,2773480762,1359893119,2600822924,528734635,1541459225],t.t)))
r=new Uint32Array(64)
q=new Uint8Array(64)
return new A.da(new A.hk(s,r,a,B.A,q,new Uint32Array(16)))}}
A.hl.prototype={
dW(a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a
for(s=this.z,r=a0.length,q=s.$flags|0,p=0;p<16;++p){if(!(p<r))return A.a(a0,p)
o=a0[p]
q&2&&A.c(s)
s[p]=o}for(p=16;p<64;++p){r=s[p-2]
o=s[p-7]
n=s[p-15]
m=s[p-16]
q&2&&A.c(s)
s[p]=((((r>>>17|r<<15)^(r>>>19|r<<13)^r>>>10)>>>0)+o>>>0)+((((n>>>7|n<<25)^(n>>>18|n<<14)^n>>>3)>>>0)+m>>>0)>>>0}r=this.y
q=r.length
if(0>=q)return A.a(r,0)
l=r[0]
if(1>=q)return A.a(r,1)
k=r[1]
if(2>=q)return A.a(r,2)
j=r[2]
if(3>=q)return A.a(r,3)
i=r[3]
if(4>=q)return A.a(r,4)
h=r[4]
if(5>=q)return A.a(r,5)
g=r[5]
if(6>=q)return A.a(r,6)
f=r[6]
if(7>=q)return A.a(r,7)
e=r[7]
for(d=l,p=0;p<64;++p,e=f,f=g,g=h,h=b,i=j,j=k,k=d,d=a){c=(e+(((h>>>6|h<<26)^(h>>>11|h<<21)^(h>>>25|h<<7))>>>0)>>>0)+(((h&g^~h&f)>>>0)+(B.dX[p]+s[p]>>>0)>>>0)>>>0
b=i+c>>>0
a=c+((((d>>>2|d<<30)^(d>>>13|d<<19)^(d>>>22|d<<10))>>>0)+((d&k^d&j^k&j)>>>0)>>>0)>>>0}r.$flags&2&&A.c(r)
r[0]=d+l>>>0
r[1]=k+r[1]>>>0
r[2]=j+r[2]>>>0
r[3]=i+r[3]>>>0
r[4]=h+r[4]>>>0
r[5]=g+r[5]>>>0
r[6]=f+r[6]>>>0
r[7]=e+r[7]>>>0}}
A.hk.prototype={
gcf(){return this.y}}
A.bX.prototype={$ibk:1}
A.bk.prototype={}
A.cr.prototype={}
A.d2.prototype={$ibk:1}
A.e9.prototype={}
A.ea.prototype={}
A.cu.prototype={$ii8:1}
A.bn.prototype={
a4(a,b){var s
if(b==null)return!1
if(b instanceof A.bn){if(b.b.a4(0,this.b))s=b.a.J(0,this.a)===0
else s=!1
return s}return!1},
gL(a){return this.a.gL(0)+this.b.gL(0)}}
A.c4.prototype={
a4(a,b){var s
if(b==null)return!1
if(b instanceof A.c4){s=b.a.J(0,this.a)
return s===0&&b.b.a4(0,this.b)}return!1},
gL(a){return this.a.gL(0)+this.b.gL(0)}}
A.fL.prototype={
l(a){return A.ih(this.a,"[","]")},
a4(a,b){var s,r,q,p,o,n
if(b==null)return!1
if(!(b instanceof A.fL))return!1
s=b.a
r=s.length
q=this.a
p=q.length
if(r!==p)return!1
for(o=0;o<p;++o){n=q[o]
if(!(o<r))return A.a(s,o)
if(n!==s[o])return!1}return!0},
gL(a){return A.e8(this.a)}}
A.fH.prototype={
gbe(){var s=this.a.gbe(),r=this.c
r===$&&A.e()
if(r)return s-10
else return s},
gaV(){var s=this.a.gaV(),r=this.c
r===$&&A.e()
if(r)return s
else return s-10},
bO(a,b,c,d,e){var s=this.c
s===$&&A.e()
if(s)return this.hO(a,b,c,d,e)
else return this.hE(a,b,c,d,e)},
hO(a,b,c,d,e){var s,r,q,p,o,n,m,l=this
if(c>l.gbe())throw A.b(A.K("Input data too large",null))
s=l.a
r=s.gbe()
q=new Uint8Array(r)
p=r-c-1
o=l.d
o===$&&A.e()
if(o){if(0>=r)return A.a(q,0)
q[0]=1
B.d.O(q,1,p,255)}else{if(0>=r)return A.a(q,0)
q[0]=2
o=l.b
o===$&&A.e()
n=p-1
if(n>1048576)A.d(A.K("Fortuna PRNG cannot generate more than 1MB of random data per invocation",null))
o=o.b
o===$&&A.e()
B.d.H(q,1,p,o.cv(n))
for(m=1;m<p;++m)while(q[m]===0){o=l.b.b
o===$&&A.e()
q[m]=o.cw()}}if(!(p>=0))return A.a(q,p)
q[p]=0
B.d.H(q,p+1,r,B.d.bj(a,b))
return s.bO(q,0,r,d,e)},
hE(a,b,c,d,e){var s,r,q,p,o,n=null,m=this.a,l=m.gbe(),k=new Uint8Array(l)
k=B.d.aP(k,0,m.bO(a,b,c,k,0))
l=k.length
if(l<this.gaV())throw A.b(A.K("Block truncated",n))
if(0>=l)return A.a(k,0)
s=k[0]
r=this.d
r===$&&A.e()
if(r&&s!==2)throw A.b(A.K("Unsupported block type for private key: "+s,n))
if(!r&&s!==1)throw A.b(A.K("Unsupported block type for public key: "+s,n))
if(l!==m.gaV())throw A.b(A.K("Block size is incorrect: "+l,n))
for(m=s===1,q=1;q<l;++q){p=k[q]
if(p===0)break
if(m&&p!==255)throw A.b(A.K("Incorrect block padding",n))}++q
if(q>l||q<10)throw A.b(A.K("No data found in block, only padding",n))
o=l-q
B.d.H(d,e,e+o,B.d.bj(k,q))
return o}}
A.fK.prototype={
gbe(){var s,r,q=this.b
if(q==null)throw A.b(A.O("Input block size cannot be calculated until init() called"))
s=q.a.gC(0)
q=this.a
q===$&&A.e()
r=s+7
if(q)return B.a.q(r,8)-1
else return B.a.q(r,8)},
gaV(){var s,r,q=this.b
if(q==null)throw A.b(A.O("Output block size cannot be calculated until init() called"))
s=q.a.gC(0)
q=this.a
q===$&&A.e()
r=s+7
if(q)return B.a.q(r,8)
else return B.a.q(r,8)-1},
bO(a,b,c,d,e){var s,r=this,q=a.length,p=b+c
if(q<p)A.d(A.ba(b,"inpOff","Not enough data for RSA cipher (length="+c+", available="+q+")"))
if(r.gbe()+1<c)A.d(A.ba(c,"len","Too large for maximum RSA cipher input block size ("+r.gbe()+")"))
s=A.uM(1,B.d.aP(a,b,p))
if(s.J(0,r.b.a)>=0)A.d(A.K("Input block too large for RSA key size",null))
return r.hB(r.ir(s),d,e)},
hB(a,b,c){var s,r,q=this,p=A.uP(a),o=q.a
o===$&&A.e()
if(o){o=p.length
if(0>=o)return A.a(p,0)
if(p[0]===0&&o>q.gaV()){s=o-1
B.d.H(b,c,c+s,B.d.bj(p,1))
return s}if(o<q.gaV()){s=q.gaV()
r=c+s
B.d.H(b,r-o,r,p)
return s}}else{o=p.length
if(0>=o)return A.a(p,0)
if(p[0]===0){s=o-1
B.d.H(b,c,c+s,B.d.bj(p,1))
return s}}B.d.aI(b,c,p)
return p.length},
ir(a){var s,r,q,p,o,n,m=this,l=m.b
if(l instanceof A.bn){s=l.c
r=a.cB(0,s)
q=m.c
q===$&&A.e()
p=r.dO(0,q,s)
l=l.d
q=a.cB(0,l)
r=m.d
r===$&&A.e()
o=q.dO(0,r,l)
n=p.al(0,o)
r=m.e
r===$&&A.e()
return n.U(0,r).A(0,s).U(0,l).v(0,o)}else return a.dO(0,l.b,l.a)}}
A.eQ.prototype={
bG(a){return(B.m[a&255]&255|(B.m[a>>>8&255]&255)<<8|(B.m[a>>>16&255]&255)<<16|B.m[a>>>24&255]<<24)>>>0},
bN(a,b){var s,r=this
t.gA.a(b)
r.c=!0
r.b=t.J.a(r.fW(!0,b))
s=t.S
if(r.c)r.d=A.lR(B.m,!0,s)
else r.d=A.lR(B.x,!0,s)},
fW(a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this,a=a1.a
a===$&&A.e()
s=a.length
if(s<16||s>32||(s&7)!==0)throw A.b(A.K("Key length not 128/192/256 bits.",null))
r=s>>>2
q=r+6
b.a=q
p=q+1
o=J.cX(p,t.L)
for(q=t.S,n=0;n<p;++n)o[n]=A.d_(4,0,!1,q)
switch(r){case 4:m=A.a0(a,0,B.i)
q=o.length
if(0>=q)return A.a(o,0)
l=o[0]
B.b.i(l,0,m)
k=A.a0(a,4,B.i)
B.b.i(l,1,k)
j=A.a0(a,8,B.i)
B.b.i(l,2,j)
i=A.a0(a,12,B.i)
B.b.i(l,3,i)
for(n=1;n<=10;++n){m=(m^b.bG((i>>>8|(i&$.ag[24])<<24)>>>0)^B.dI[n-1])>>>0
if(!(n<q))return A.a(o,n)
a=o[n]
B.b.i(a,0,m)
k=(k^m)>>>0
B.b.i(a,1,k)
j=(j^k)>>>0
B.b.i(a,2,j)
i=(i^j)>>>0
B.b.i(a,3,i)}break
case 6:m=A.a0(a,0,B.i)
q=o.length
if(0>=q)return A.a(o,0)
l=o[0]
B.b.i(l,0,m)
k=A.a0(a,4,B.i)
B.b.i(l,1,k)
j=A.a0(a,8,B.i)
B.b.i(l,2,j)
i=A.a0(a,12,B.i)
B.b.i(l,3,i)
h=A.a0(a,16,B.i)
g=A.a0(a,20,B.i)
for(n=1,f=1;;){if(!(n<q))return A.a(o,n)
a=o[n]
B.b.i(a,0,h)
B.b.i(a,1,g)
e=f<<1
m=(m^b.bG((g>>>8|(g&$.ag[24])<<24)>>>0)^f)>>>0
B.b.i(a,2,m)
k=(k^m)>>>0
B.b.i(a,3,k)
j=(j^k)>>>0
a=n+1
if(!(a<q))return A.a(o,a)
a=o[a]
B.b.i(a,0,j)
i=(i^j)>>>0
B.b.i(a,1,i)
h=(h^i)>>>0
B.b.i(a,2,h)
g=(g^h)>>>0
B.b.i(a,3,g)
f=e<<1
m=(m^b.bG((g>>>8|(g&$.ag[24])<<24)>>>0)^e)>>>0
a=n+2
if(!(a<q))return A.a(o,a)
a=o[a]
B.b.i(a,0,m)
k=(k^m)>>>0
B.b.i(a,1,k)
j=(j^k)>>>0
B.b.i(a,2,j)
i=(i^j)>>>0
B.b.i(a,3,i)
n+=3
if(n>=13)break
h=(h^i)>>>0
g=(g^h)>>>0}break
case 8:m=A.a0(a,0,B.i)
q=o.length
if(0>=q)return A.a(o,0)
l=o[0]
B.b.i(l,0,m)
k=A.a0(a,4,B.i)
B.b.i(l,1,k)
j=A.a0(a,8,B.i)
B.b.i(l,2,j)
i=A.a0(a,12,B.i)
B.b.i(l,3,i)
h=A.a0(a,16,B.i)
if(1>=q)return A.a(o,1)
l=o[1]
B.b.i(l,0,h)
g=A.a0(a,20,B.i)
B.b.i(l,1,g)
d=A.a0(a,24,B.i)
B.b.i(l,2,d)
c=A.a0(a,28,B.i)
B.b.i(l,3,c)
for(n=2,f=1;;f=e){e=f<<1
m=(m^b.bG((c>>>8|(c&$.ag[24])<<24)>>>0)^f)>>>0
if(!(n<q))return A.a(o,n)
a=o[n]
B.b.i(a,0,m)
k=(k^m)>>>0
B.b.i(a,1,k)
j=(j^k)>>>0
B.b.i(a,2,j)
i=(i^j)>>>0
B.b.i(a,3,i);++n
if(n>=15)break
h=(h^b.bG(i))>>>0
if(!(n<q))return A.a(o,n)
a=o[n]
B.b.i(a,0,h)
g=(g^h)>>>0
B.b.i(a,1,g)
d=(d^g)>>>0
B.b.i(a,2,d)
c=(c^d)>>>0
B.b.i(a,3,c);++n}break
default:throw A.b(A.O("Should never get here"))}return o},
hP(b2,b3,b4,b5,b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1
t.J.a(b6)
s=A.a0(b2,b3,B.i)
r=A.a0(b2,b3+4,B.i)
q=A.a0(b2,b3+8,B.i)
p=A.a0(b2,b3+12,B.i)
o=b6.length
if(0>=o)return A.a(b6,0)
n=b6[0]
m=s^n[0]
l=r^n[1]
k=q^n[2]
j=p^n[3]
for(n=this.a-1,i=1;i<n;){h=B.h[m&255]
g=B.h[l>>>8&255]
f=$.ag[8]
e=B.h[k>>>16&255]
d=$.ag[16]
c=B.h[j>>>24&255]
b=$.ag[24]
if(!(i<o))return A.a(b6,i)
a=b6[i]
a0=h^(g>>>24|(g&f)<<8)^(e>>>16|(e&d)<<16)^(c>>>8|(c&b)<<24)^a[0]
c=B.h[l&255]
e=B.h[k>>>8&255]
g=B.h[j>>>16&255]
h=B.h[m>>>24&255]
a1=c^(e>>>24|(e&f)<<8)^(g>>>16|(g&d)<<16)^(h>>>8|(h&b)<<24)^a[1]
h=B.h[k&255]
g=B.h[j>>>8&255]
e=B.h[m>>>16&255]
c=B.h[l>>>24&255]
a2=h^(g>>>24|(g&f)<<8)^(e>>>16|(e&d)<<16)^(c>>>8|(c&b)<<24)^a[2]
c=B.h[j&255]
m=B.h[m>>>8&255]
l=B.h[l>>>16&255]
k=B.h[k>>>24&255];++i
j=c^(m>>>24|(m&f)<<8)^(l>>>16|(l&d)<<16)^(k>>>8|(k&b)<<24)^a[3]
a=B.h[a0&255]
k=B.h[a1>>>8&255]
l=B.h[a2>>>16&255]
m=B.h[j>>>24&255]
if(!(i<o))return A.a(b6,i)
c=b6[i]
m=a^(k>>>24|(k&f)<<8)^(l>>>16|(l&d)<<16)^(m>>>8|(m&b)<<24)^c[0]
l=B.h[a1&255]
k=B.h[a2>>>8&255]
a=B.h[j>>>16&255]
e=B.h[a0>>>24&255]
l=l^(k>>>24|(k&f)<<8)^(a>>>16|(a&d)<<16)^(e>>>8|(e&b)<<24)^c[1]
e=B.h[a2&255]
a=B.h[j>>>8&255]
k=B.h[a0>>>16&255]
g=B.h[a1>>>24&255]
k=e^(a>>>24|(a&f)<<8)^(k>>>16|(k&d)<<16)^(g>>>8|(g&b)<<24)^c[2]
g=B.h[j&255]
a=B.h[a0>>>8&255]
e=B.h[a1>>>16&255]
h=B.h[a2>>>24&255];++i
j=g^(a>>>24|(a&f)<<8)^(e>>>16|(e&d)<<16)^(h>>>8|(h&b)<<24)^c[3]}o=B.h[m&255]
n=A.a5(B.h[l>>>8&255],24)
h=A.a5(B.h[k>>>16&255],16)
g=A.a5(B.h[j>>>24&255],8)
if(!(i<b6.length))return A.a(b6,i)
a0=o^n^h^g^b6[i][0]
g=B.h[l&255]
h=A.a5(B.h[k>>>8&255],24)
n=A.a5(B.h[j>>>16&255],16)
o=A.a5(B.h[m>>>24&255],8)
if(!(i<b6.length))return A.a(b6,i)
a1=g^h^n^o^b6[i][1]
o=B.h[k&255]
n=A.a5(B.h[j>>>8&255],24)
h=A.a5(B.h[m>>>16&255],16)
g=A.a5(B.h[l>>>24&255],8)
if(!(i<b6.length))return A.a(b6,i)
a2=o^n^h^g^b6[i][2]
g=B.h[j&255]
m=A.a5(B.h[m>>>8&255],24)
l=A.a5(B.h[l>>>16&255],16)
k=A.a5(B.h[k>>>24&255],8)
j=i+1
h=b6.length
if(!(i<h))return A.a(b6,i)
a3=g^m^l^k^b6[i][3]
k=B.m[a0&255]
l=B.m[a1>>>8&255]
m=this.d
g=a2>>>16&255
n=m.length
if(!(g<n))return A.a(m,g)
g=m[g]
o=a3>>>24&255
if(!(o<n))return A.a(m,o)
o=m[o]
if(!(j<h))return A.a(b6,j)
h=b6[j]
f=h[0]
e=a1&255
if(!(e<n))return A.a(m,e)
e=m[e]
d=B.m[a2>>>8&255]
c=B.m[a3>>>16&255]
b=a0>>>24&255
if(!(b<n))return A.a(m,b)
b=m[b]
a=h[1]
a4=a2&255
if(!(a4<n))return A.a(m,a4)
a4=m[a4]
a5=B.m[a3>>>8&255]
a6=B.m[a0>>>16&255]
a7=B.m[a1>>>24&255]
a8=h[2]
a9=a3&255
if(!(a9<n))return A.a(m,a9)
a9=m[a9]
b0=a0>>>8&255
if(!(b0<n))return A.a(m,b0)
b0=m[b0]
b1=a1>>>16&255
if(!(b1<n))return A.a(m,b1)
b1=m[b1]
m=B.m[a2>>>24&255]
h=h[3]
A.cS((k&255^(l&255)<<8^(g&255)<<16^o<<24^f)>>>0,b4,b5,B.i)
A.cS((e&255^(d&255)<<8^(c&255)<<16^b<<24^a)>>>0,b4,b5+4,B.i)
A.cS((a4&255^(a5&255)<<8^(a6&255)<<16^a7<<24^a8)>>>0,b4,b5+8,B.i)
A.cS((a9&255^(b0&255)<<8^(b1&255)<<16^m<<24^h)>>>0,b4,b5+12,B.i)},
hH(b2,b3,b4,b5,b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1
t.J.a(b6)
s=A.a0(b2,b3,B.i)
r=A.a0(b2,b3+4,B.i)
q=A.a0(b2,b3+8,B.i)
p=A.a0(b2,b3+12,B.i)
o=this.a
n=b6.length
if(!(o<n))return A.a(b6,o)
m=b6[o]
l=s^m[0]
k=r^m[1]
j=q^m[2]
i=o-1
h=p^m[3]
for(o=k;i>1;){m=B.f[l&255]
g=B.f[h>>>8&255]
f=$.ag[8]
e=B.f[j>>>16&255]
d=$.ag[16]
c=B.f[o>>>24&255]
b=$.ag[24]
if(!(i<n))return A.a(b6,i)
k=b6[i]
a=m^(g>>>24|(g&f)<<8)^(e>>>16|(e&d)<<16)^(c>>>8|(c&b)<<24)^k[0]
c=B.f[o&255]
e=B.f[l>>>8&255]
g=B.f[h>>>16&255]
m=B.f[j>>>24&255]
a0=c^(e>>>24|(e&f)<<8)^(g>>>16|(g&d)<<16)^(m>>>8|(m&b)<<24)^k[1]
m=B.f[j&255]
g=B.f[o>>>8&255]
e=B.f[l>>>16&255]
c=B.f[h>>>24&255]
a1=m^(g>>>24|(g&f)<<8)^(e>>>16|(e&d)<<16)^(c>>>8|(c&b)<<24)^k[2]
c=B.f[h&255]
j=B.f[j>>>8&255]
o=B.f[o>>>16&255]
l=B.f[l>>>24&255];--i
h=c^(j>>>24|(j&f)<<8)^(o>>>16|(o&d)<<16)^(l>>>8|(l&b)<<24)^k[3]
k=B.f[a&255]
l=B.f[h>>>8&255]
o=B.f[a1>>>16&255]
j=B.f[a0>>>24&255]
if(!(i<n))return A.a(b6,i)
c=b6[i]
l=k^(l>>>24|(l&f)<<8)^(o>>>16|(o&d)<<16)^(j>>>8|(j&b)<<24)^c[0]
j=B.f[a0&255]
o=B.f[a>>>8&255]
k=B.f[h>>>16&255]
e=B.f[a1>>>24&255]
o=j^(o>>>24|(o&f)<<8)^(k>>>16|(k&d)<<16)^(e>>>8|(e&b)<<24)^c[1]
e=B.f[a1&255]
k=B.f[a0>>>8&255]
j=B.f[a>>>16&255]
g=B.f[h>>>24&255]
j=e^(k>>>24|(k&f)<<8)^(j>>>16|(j&d)<<16)^(g>>>8|(g&b)<<24)^c[2]
g=B.f[h&255]
k=B.f[a1>>>8&255]
e=B.f[a0>>>16&255]
m=B.f[a>>>24&255];--i
h=g^(k>>>24|(k&f)<<8)^(e>>>16|(e&d)<<16)^(m>>>8|(m&b)<<24)^c[3]}n=B.f[l&255]
m=A.a5(B.f[h>>>8&255],24)
g=A.a5(B.f[j>>>16&255],16)
f=A.a5(B.f[o>>>24&255],8)
if(!(i>=0&&i<b6.length))return A.a(b6,i)
a=n^m^g^f^b6[i][0]
f=B.f[o&255]
g=A.a5(B.f[l>>>8&255],24)
m=A.a5(B.f[h>>>16&255],16)
n=A.a5(B.f[j>>>24&255],8)
if(!(i<b6.length))return A.a(b6,i)
a0=f^g^m^n^b6[i][1]
n=B.f[j&255]
m=A.a5(B.f[o>>>8&255],24)
g=A.a5(B.f[l>>>16&255],16)
f=A.a5(B.f[h>>>24&255],8)
if(!(i<b6.length))return A.a(b6,i)
a1=n^m^g^f^b6[i][2]
f=B.f[h&255]
j=A.a5(B.f[j>>>8&255],24)
o=A.a5(B.f[o>>>16&255],16)
l=A.a5(B.f[l>>>24&255],8)
g=b6.length
if(!(i<g))return A.a(b6,i)
h=f^j^o^l^b6[i][3]
l=B.x[a&255]
o=this.d
j=h>>>8&255
f=o.length
if(!(j<f))return A.a(o,j)
j=o[j]
m=a1>>>16&255
if(!(m<f))return A.a(o,m)
m=o[m]
n=B.x[a0>>>24&255]
if(0>=g)return A.a(b6,0)
g=b6[0]
e=g[0]
d=a0&255
if(!(d<f))return A.a(o,d)
d=o[d]
c=a>>>8&255
if(!(c<f))return A.a(o,c)
c=o[c]
b=B.x[h>>>16&255]
k=a1>>>24&255
if(!(k<f))return A.a(o,k)
k=o[k]
a2=g[1]
a3=a1&255
if(!(a3<f))return A.a(o,a3)
a3=o[a3]
a4=B.x[a0>>>8&255]
a5=B.x[a>>>16&255]
a6=h>>>24&255
if(!(a6<f))return A.a(o,a6)
a6=o[a6]
a7=g[2]
a8=B.x[h&255]
a9=a1>>>8&255
if(!(a9<f))return A.a(o,a9)
a9=o[a9]
b0=a0>>>16&255
if(!(b0<f))return A.a(o,b0)
b0=o[b0]
b1=a>>>24&255
if(!(b1<f))return A.a(o,b1)
b1=o[b1]
g=g[3]
A.cS((l&255^(j&255)<<8^(m&255)<<16^n<<24^e)>>>0,b4,b5,B.i)
A.cS((d&255^(c&255)<<8^(b&255)<<16^k<<24^a2)>>>0,b4,b5+4,B.i)
A.cS((a3&255^(a4&255)<<8^(a5&255)<<16^a6<<24^a7)>>>0,b4,b5+8,B.i)
A.cS((a8&255^(a9&255)<<8^(b0&255)<<16^b1<<24^g)>>>0,b4,b5+12,B.i)}}
A.fO.prototype={
jH(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7
for(s=this.r,r=s.length,q=16;q<64;++q){p=q-2
if(!(p<r))return A.a(s,p)
p=s[p]
o=B.a.n(p,17)
n=$.ag[15]
m=B.a.n(p,19)
l=$.ag[13]
k=B.a.n(p,10)
j=q-7
if(!(j<r))return A.a(s,j)
j=s[j]
i=q-15
if(!(i<r))return A.a(s,i)
i=s[i]
h=B.a.n(i,7)
g=$.ag[25]
f=B.a.n(i,18)
e=$.ag[14]
d=B.a.n(i,3)
c=q-16
if(!(c<r))return A.a(s,c)
B.b.i(s,q,(((o|(p&n)<<15)^(m|(p&l)<<13)^k)>>>0)+j+(((h|(i&g)<<25)^(f|(i&e)<<14)^d)>>>0)+s[c]>>>0)}p=this.f
o=p.length
if(0>=o)return A.a(p,0)
b=p[0]
if(1>=o)return A.a(p,1)
a=p[1]
if(2>=o)return A.a(p,2)
a0=p[2]
if(3>=o)return A.a(p,3)
a1=p[3]
if(4>=o)return A.a(p,4)
a2=p[4]
if(5>=o)return A.a(p,5)
a3=p[5]
if(6>=o)return A.a(p,6)
a4=p[6]
if(7>=o)return A.a(p,7)
a5=p[7]
for(a6=b,q=0,a7=0;a7<8;++a7){o=B.a.n(a2,6)
n=$.ag[26]
m=B.a.n(a2,11)
l=$.ag[21]
k=B.a.n(a2,25)
j=$.ag[7]
if(!(q<64))return A.a($.aF,q)
i=$.aF[q]
if(!(q<r))return A.a(s,q)
a5=a5+(((o|(a2&n)<<26)^(m|(a2&l)<<21)^(k|(a2&j)<<7))>>>0)+((a2&a3^~a2&a4)>>>0)+i+s[q]>>>0
a1=a1+a5>>>0
i=B.a.n(a6,2)
k=$.ag[30]
m=B.a.n(a6,13)
o=$.ag[19]
h=B.a.n(a6,22)
g=$.ag[10]
f=a6&a
a5=a5+(((i|(a6&k)<<30)^(m|(a6&o)<<19)^(h|(a6&g)<<10))>>>0)+((f^a6&a0^a&a0)>>>0)>>>0;++q
if(!(q<64))return A.a($.aF,q)
h=$.aF[q]
if(!(q<r))return A.a(s,q)
a4=a4+(((a1>>>6|(a1&n)<<26)^(a1>>>11|(a1&l)<<21)^(a1>>>25|(a1&j)<<7))>>>0)+((a1&a2^~a1&a3)>>>0)+h+s[q]>>>0
a0=a0+a4>>>0
h=a5&a6
a4=a4+(((a5>>>2|(a5&k)<<30)^(a5>>>13|(a5&o)<<19)^(a5>>>22|(a5&g)<<10))>>>0)+((h^a5&a^f)>>>0)>>>0;++q
if(!(q<64))return A.a($.aF,q)
f=$.aF[q]
if(!(q<r))return A.a(s,q)
a3=a3+(((a0>>>6|(a0&n)<<26)^(a0>>>11|(a0&l)<<21)^(a0>>>25|(a0&j)<<7))>>>0)+((a0&a1^~a0&a2)>>>0)+f+s[q]>>>0
a=a+a3>>>0
f=a4&a5
a3=a3+(((a4>>>2|(a4&k)<<30)^(a4>>>13|(a4&o)<<19)^(a4>>>22|(a4&g)<<10))>>>0)+((f^a4&a6^h)>>>0)>>>0;++q
if(!(q<64))return A.a($.aF,q)
h=$.aF[q]
if(!(q<r))return A.a(s,q)
a2=a2+(((a>>>6|(a&n)<<26)^(a>>>11|(a&l)<<21)^(a>>>25|(a&j)<<7))>>>0)+((a&a0^~a&a1)>>>0)+h+s[q]>>>0
a6=a6+a2>>>0
h=a3&a4
a2=a2+(((a3>>>2|(a3&k)<<30)^(a3>>>13|(a3&o)<<19)^(a3>>>22|(a3&g)<<10))>>>0)+((h^a3&a5^f)>>>0)>>>0;++q
if(!(q<64))return A.a($.aF,q)
f=$.aF[q]
if(!(q<r))return A.a(s,q)
a1=a1+(((a6>>>6|(a6&n)<<26)^(a6>>>11|(a6&l)<<21)^(a6>>>25|(a6&j)<<7))>>>0)+((a6&a^~a6&a0)>>>0)+f+s[q]>>>0
a5=a5+a1>>>0
f=a2&a3
a1=a1+(((a2>>>2|(a2&k)<<30)^(a2>>>13|(a2&o)<<19)^(a2>>>22|(a2&g)<<10))>>>0)+((f^a2&a4^h)>>>0)>>>0;++q
if(!(q<64))return A.a($.aF,q)
h=$.aF[q]
if(!(q<r))return A.a(s,q)
a0=a0+(((a5>>>6|(a5&n)<<26)^(a5>>>11|(a5&l)<<21)^(a5>>>25|(a5&j)<<7))>>>0)+((a5&a6^~a5&a)>>>0)+h+s[q]>>>0
a4=a4+a0>>>0
h=a1&a2
a0=a0+(((a1>>>2|(a1&k)<<30)^(a1>>>13|(a1&o)<<19)^(a1>>>22|(a1&g)<<10))>>>0)+((h^a1&a3^f)>>>0)>>>0;++q
if(!(q<64))return A.a($.aF,q)
f=$.aF[q]
if(!(q<r))return A.a(s,q)
a=a+(((a4>>>6|(a4&n)<<26)^(a4>>>11|(a4&l)<<21)^(a4>>>25|(a4&j)<<7))>>>0)+((a4&a5^~a4&a6)>>>0)+f+s[q]>>>0
a3=a3+a>>>0
f=a0&a1
a=a+(((a0>>>2|(a0&k)<<30)^(a0>>>13|(a0&o)<<19)^(a0>>>22|(a0&g)<<10))>>>0)+((f^a0&a2^h)>>>0)>>>0;++q
if(!(q<64))return A.a($.aF,q)
h=$.aF[q]
if(!(q<r))return A.a(s,q)
a6=a6+(((a3>>>6|(a3&n)<<26)^(a3>>>11|(a3&l)<<21)^(a3>>>25|(a3&j)<<7))>>>0)+((a3&a4^~a3&a5)>>>0)+h+s[q]>>>0
a2=a2+a6>>>0
a6=a6+(((a>>>2|(a&k)<<30)^(a>>>13|(a&o)<<19)^(a>>>22|(a&g)<<10))>>>0)+((a&a0^a&a1^f)>>>0)>>>0;++q}B.b.i(p,0,b+a6>>>0)
B.b.i(p,1,p[1]+a>>>0)
B.b.i(p,2,p[2]+a0>>>0)
B.b.i(p,3,p[3]+a1>>>0)
B.b.i(p,4,p[4]+a2>>>0)
B.b.i(p,5,p[5]+a3>>>0)
B.b.i(p,6,p[6]+a4>>>0)
B.b.i(p,7,p[7]+a5>>>0)}}
A.f3.prototype={
cw(){return A.A(this.ed(new A.ib(this)))},
cv(a){return t.p.a(this.ed(new A.ia(this,a)))},
ed(a){var s,r,q,p=this
if(p.c)return a.$0()
else{p.c=!0
s=a.$0()
r=p.d
r===$&&A.e()
q=p.cv(r)
r=p.a
r===$&&A.e()
r.e0(new A.cr(q))
p.c=!1
return s}},
$ied:1}
A.ib.prototype={
$0(){var s=this.a.a
s===$&&A.e()
return s.cw()},
$S:4}
A.ia.prototype={
$0(){var s=this.a.a
s===$&&A.e()
return s.cv(this.b)},
$S:55}
A.f8.prototype={
e0(a){var s,r=this,q=r.c
q===$&&A.e()
r.d=q.length
q=r.a
if(a instanceof A.d2){s=r.b
s===$&&A.e()
B.d.aI(s,0,a.a)
q.bN(!0,a.b)}else q.bN(!0,a)},
cw(){var s,r,q,p,o=this,n=o.d
n===$&&A.e()
s=o.c
s===$&&A.e()
if(n===s.length){n=o.a
r=o.b
r===$&&A.e()
if(16>r.byteLength)A.d(A.K("Input buffer too short",null))
if(16>s.byteLength)A.d(A.K("Output buffer too short",null))
q=n.c
p=n.b
if(q){p===$&&A.e()
n.hP(r,0,s,0,p)}else{p===$&&A.e()
n.hH(r,0,s,0,p)}o.d=0
o.i4()}n=o.c
s=o.d
o.d=s+1
if(s>>>0!==s||s>=n.length)return A.a(n,s)
return n[s]&255},
i4(){var s,r,q,p=this.b
p===$&&A.e()
s=p.length
r=s
do{--r
if(!(r>=0))return A.a(p,r)
q=p[r]
p.$flags&2&&A.c(p)
p[r]=q+1}while(p[r]===0)}}
A.fh.prototype={$ied:1}
A.iA.prototype={
bN(a,b){var s,r,q,p,o,n,m,l,k,j=null
this.d=a
t.dx.a(b)
s=b.a
if(a&&!(s instanceof A.bn))throw A.b(A.K("Signing requires private key",j))
if(!a&&!(s instanceof A.c4))throw A.b(A.K("Verification requires public key",j))
this.b.ag()
r=this.a
q=J.ii(0,t.S)
q=new A.eQ(q)
p=new A.fh(q)
o=new A.f3(!1)
q=new A.f8(q)
q.b=new Uint8Array(16)
q.c=new Uint8Array(16)
q.d=16
o.a=q
p.b=o
r.b=p
q=$.p7().jD().e_(32)
o=q.length
if(o!==32)A.d(A.K("Fortuna PRNG can only be used with 256 bits keys",j))
n=new Uint8Array(16)
n[15]=1
p=p.b
p===$&&A.e()
m=t.aw
q=new A.d2(n,new A.cr(q),m)
if(m.b(q)){p.d=o
p=p.a
p===$&&A.e()
p.e0(q)}else A.d(A.K("Only types ParametersWithIV<KeyParameter> or KeyParameter allowed for seeding",j))
q=r.a
t.eq.a(b)
q.a=a
q.b=s
if(s instanceof A.bn){p=s.c
o=$.al()
l=p.al(0,o)
m=s.d
k=m.al(0,o)
o=s.b
q.c=o.cB(0,l)
q.d=o.cB(0,k)
q.e=m.dN(0,p)}r.d=s instanceof A.bn
r.c=a},
jR(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=h.d
g===$&&A.e()
if(g)throw A.b(A.O("Signer was not initialised for signature verification"))
q=new Uint8Array(32)
g=h.b
g.ag()
g.ap(a,0,a.length)
g.cg(q,0)
g=h.a
p=g.gaV()
s=new Uint8Array(p)
try{p=b.a
r=g.bO(p,0,p.length,s,0)
s=J.pO(s,0,r)}catch(o){if(A.a3(o) instanceof A.aO)return!1
else throw o}n=h.eq(q)
g=n.length
if(J.a6(s)===g){for(m=0;m<J.a6(s);++m){p=J.b0(s,m)
if(!(m<g))return A.a(n,m)
if(p!==n[m])return!1}return!0}else if(J.a6(s)===g-2){l=J.a6(s)-32-2
k=g-32-2
if(1>=g)return A.a(n,1)
p=n[1]
n.$flags&2&&A.c(n)
n[1]=p-2
if(3>=g)return A.a(n,3)
n[3]=n[3]-2
for(j=0,m=0;m<32;++m){p=J.b0(s,l+m)
i=k+m
if(!(i>=0))return A.a(n,i)
j|=p^n[i]}for(m=0;m<l;++m){p=J.b0(s,m)
if(!(m<g))return A.a(n,m)
j|=p^n[m]}return j===0}else return!1},
eq(a){var s,r,q,p,o,n,m=this.c
m===$&&A.e()
s=m.length
r=a.length
q=4+s+2+2+r
p=new Uint8Array(q)
p[0]=48
p[1]=q-2
p[2]=48
p[3]=s+2
B.d.aI(p,4,m)
o=4+this.c.length
n=o+1
if(!(o<q))return A.a(p,o)
p[o]=5
o=n+1
if(!(n<q))return A.a(p,n)
p[n]=0
n=o+1
if(!(o<q))return A.a(p,o)
p[o]=4
if(!(n<q))return A.a(p,n)
p[n]=r
B.d.aI(p,n+1,a)
return p},
i1(a){var s,r,q,p,o=a.length,n=B.a.q(o,2),m=new Uint8Array(n)
for(s=0;s<o;s=r){r=s+2
q=A.hB(B.e.a7(a,s,r),null,16)
p=B.a.q(s,2)
if(!(p<n))return A.a(m,p)
m[p]=q}return m}}
A.f5.prototype={$ilH:1}
A.f6.prototype={$inc:1}
A.f7.prototype={$ilJ:1}
A.fA.prototype={
ag(){var s,r=this
r.a.fY(0)
r.c=0
B.d.O(r.b,0,4,0)
r.w=0
s=r.r
B.b.O(s,0,s.length,0)
s=r.f
B.b.i(s,0,1779033703)
B.b.i(s,1,3144134277)
B.b.i(s,2,1013904242)
B.b.i(s,3,2773480762)
B.b.i(s,4,1359893119)
B.b.i(s,5,2600822924)
B.b.i(s,6,528734635)
B.b.i(s,7,1541459225)},
cE(a){var s,r=this,q=r.b,p=r.c
p===$&&A.e()
s=p+1
r.c=s
q.$flags&2&&A.c(q)
if(!(p<4))return A.a(q,p)
q[p]=a&255
if(s===4){r.eU(q,0)
r.c=0}r.a.e3(1)},
ap(a,b,c){var s=this.iv(a,b,c)
b+=s
c-=s
s=this.iw(a,b,c)
this.is(a,b+s,c-s)},
cg(a,b){var s,r=this,q=A.nC(r.a),p=q.a
p===$&&A.e()
p=A.mE(p,3)
q.a=p
s=q.b
s===$&&A.e()
q.a=(p|s>>>29)>>>0
q.b=A.mE(s,3)
r.iu()
r.it(q)
r.cY()
r.ie(a,b)
r.ag()
return 32},
eU(a,b){var s=this,r=s.w
r===$&&A.e()
s.w=r+1
B.b.i(s.r,r,A.a0(a,b,s.d))
if(s.w===16)s.cY()},
cY(){this.jH()
this.w=0
B.b.O(this.r,0,16,0)},
is(a,b,c){var s
for(s=a.length;c>0;){if(!(b<s))return A.a(a,b)
this.cE(a[b]);++b;--c}},
iw(a,b,c){var s,r
for(s=this.a,r=0;c>4;){this.eU(a,b)
b+=4
c-=4
s.e3(4)
r+=4}return r},
iv(a,b,c){var s,r=a.length,q=0
for(;;){s=this.c
s===$&&A.e()
if(!(s!==0&&c>0))break
if(!(b<r))return A.a(a,b)
this.cE(a[b]);++b;--c;++q}return q},
iu(){this.cE(128)
for(;;){var s=this.c
s===$&&A.e()
if(!(s!==0))break
this.cE(0)}},
it(a){var s,r=this,q=r.w
q===$&&A.e()
if(q>14)r.cY()
q=r.d
switch(q){case B.i:q=r.r
s=a.b
s===$&&A.e()
B.b.i(q,14,s)
s=a.a
s===$&&A.e()
B.b.i(q,15,s)
break
case B.A:q=r.r
s=a.a
s===$&&A.e()
B.b.i(q,14,s)
s=a.b
s===$&&A.e()
B.b.i(q,15,s)
break
default:throw A.b(A.O("Invalid endianness: "+q.l(0)))}},
ie(a,b){var s,r,q,p,o,n,m,l
for(s=this.e,r=a.length,q=this.f,p=q.length,o=this.d,n=0;n<s;++n){if(!(n<p))return A.a(q,n)
m=q[n]
l=J.du(B.d.gR(a),a.byteOffset,r)
l.$flags&2&&A.c(l,11)
l.setUint32(b+n*4,m,B.i===o)}}}
A.fP.prototype={
cv(a){var s,r,q=new Uint8Array(a)
for(s=0;s<a;++s){r=this.cw()
if(!(s<a))return A.a(q,s)
q[s]=r}return q},
$ied:1}
A.iw.prototype={}
A.ix.prototype={
hc(){var s
try{$.lx()
$.lW=!0}catch(s){if(t.d0.b(A.a3(s)))$.lW=!1
else throw s}},
jD(){if($.lW)return new A.ka($.lx())
else return new A.kb()}}
A.ka.prototype={
e_(a){var s,r,q=J.cX(a,t.S)
for(s=this.a,r=0;r<a;++r)q[r]=s.fG(256)
return new Uint8Array(A.T(q))}}
A.kb.prototype={
e_(a){var s=new Uint8Array(a),r=t.h.a(B.d.gR(s))
A.di(A.qc(A.p(v.G.require("crypto")),"randomFillSync",r,null,null,null))
return s}}
A.d3.prototype={
a4(a,b){var s,r,q
if(b==null)return!1
s=!1
if(b instanceof A.d3){r=this.a
r===$&&A.e()
q=b.a
q===$&&A.e()
if(r===q){s=this.b
s===$&&A.e()
r=b.b
r===$&&A.e()
r=s===r
s=r}}return s},
aG(a,b){var s
t.b5.a(b)
s=this.a
s===$&&A.e()
s=B.a.bg(s,b.gi2())
if(!s)b.gi2()
return s||this.a4(0,b)},
e1(a,b){var s,r=this
if(a instanceof A.d3){s=a.a
s===$&&A.e()
r.a=s
s=a.b
s===$&&A.e()
r.b=s}else{r.a=0
r.b=A.A(a)}},
fY(a){return this.e1(a,null)},
e3(a){var s,r=this,q=r.b
q===$&&A.e()
s=q+a
q=s>>>0
r.b=q
if(s!==q){q=r.a
q===$&&A.e();++q
r.a=q
r.a=q>>>0}},
l(a){var s=this,r=new A.bp(""),q=s.a
q===$&&A.e()
s.eQ(r,q)
q=s.b
q===$&&A.e()
s.eQ(r,q)
q=r.a
return q.charCodeAt(0)==0?q:q},
eQ(a,b){var s,r=B.a.ah(b,16)
for(s=8-r.length;s>0;--s)a.a+="0"
a.a+=r},
gL(a){var s,r=this.a
r===$&&A.e()
s=this.b
s===$&&A.e()
return A.iu(r,s,B.t,B.t)}}
A.lp.prototype={
$1(a){var s,r=A.p(A.p(a).data)
if(A.r(r.operation)==="cancel"){if($.ht&&A.r(r.jobId)===$.ku){$.hu=!0
s=$.eG
if(s!=null&&(s.a.a&30)===0)s.dA(B.k)}return}if(A.r(r.operation)==="commit"){s=$.eG
if($.ht&&A.r(r.jobId)===$.ku&&!$.hu&&s!=null&&(s.a.a&30)===0)s.j1()
return}if($.ht){this.a.postMessage({kind:"error",errorCode:"operationFailed"})
return}$.ht=!0
$.ku=A.r(r.jobId)
$.hu=!1
A.a_(this.a,r)},
$S:56}
A.l1.prototype={
$1(a){return this.a.d=a},
$S:57}
A.l0.prototype={
$0(){return $.hu},
$S:7}
A.l2.prototype={
$2(a,b){var s
A.an(this.b)
s=this.a
s.d=s.c=b
this.c.postMessage({kind:"progress",value:a,phase:b})},
$S:1}
A.kV.prototype={
$2(a,b){return A.A(a)+t.bm.a(b).length},
$S:58}
A.kW.prototype={
$1(a){return this.a.$2(a,"preparingSigning")},
$S:59}
A.kX.prototype={
$1(a){return this.fT(a)},
fT(a){var s=0,r=A.x(t.H),q=this,p,o,n
var $async$$1=A.y(function(b,c){if(b===1)return A.u(c,r)
for(;;)switch(s){case 0:n=q.a
n.d="checkOutputSpace"
n.a=a
s=2
return A.j(A.dp(q.b),$async$$1)
case 2:p=c
o=p.gaX()
n.b=o==null?n.b:o
A.an(q.c)
return A.v(null,r)}})
return A.w($async$$1,r)},
$S:60}
A.kY.prototype={
$2(a,b){var s=this.b?a*0.9:a
return this.a.$2(s,b)},
$S:1}
A.l_.prototype={
$2(a,b){return this.a.$2(0.9+a*0.1,"finalizing")},
$S:1}
A.kZ.prototype={
$0(){var s=0,r=A.x(t.H),q=1,p=[],o=[],n=this,m,l,k
var $async$$0=A.y(function(a,b){if(a===1){p.push(b)
s=q}for(;;)switch(s){case 0:A.an(n.b)
n.a.d="awaitCommitPermission"
m=new A.cz(new A.S($.Z,t.cd),t.ez)
$.eG=m
n.c.postMessage({kind:"commitReady"})
q=2
s=5
return A.j(m.a,$async$$0)
case 5:o.push(4)
s=3
break
case 2:o=[1]
case 3:q=1
l=$.eG
k=m
if(l==null?k==null:l===k)$.eG=null
s=o.pop()
break
case 4:return A.v(null,r)
case 1:return A.u(p.at(-1),r)}})
return A.w($async$$0,r)},
$S:61};(function aliases(){var s=J.c0.prototype
s.h6=s.l
s=A.z.prototype
s.e4=s.F
s=A.bc.prototype
s.h8=s.K
s.h9=s.b8
s.ha=s.bS
s.h7=s.bR})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._instance_1i,q=hunkHelpers._static_0,p=hunkHelpers._static_1,o=hunkHelpers.installStaticTearOff,n=hunkHelpers.installInstanceTearOff,m=hunkHelpers._instance_0i
s(J,"tf","qb",62)
r(J.bB.prototype,"gjl","b7",8)
q(A,"ts","qo",4)
p(A,"uE","qU",3)
p(A,"uF","qV",3)
p(A,"uG","qW",3)
q(A,"oJ","ud",0)
p(A,"uJ","rV",11)
o(A,"uK",1,null,["$3$onError$radix","$1"],["hB",function(a){return A.hB(a,null,null)}],42,0)
n(A.fZ.prototype,"giY",0,5,null,["$5"],["dw"],40,0,0)
m(A.bj.prototype,"gj","Z",2)
m(A.dv.prototype,"gj","Z",2)
m(A.dy.prototype,"gj","Z",2)
m(A.ev.prototype,"gj","Z",2)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(A.F,null)
q(A.F,[A.lO,J.fq,A.ec,J.cl,A.cA,A.l,A.dH,A.R,A.z,A.iC,A.bG,A.e_,A.cy,A.dP,A.ee,A.dM,A.aA,A.c8,A.b4,A.dI,A.cE,A.bJ,A.bY,A.iF,A.it,A.dN,A.ex,A.a9,A.im,A.bE,A.bF,A.dY,A.dU,A.eq,A.h0,A.fR,A.ho,A.h4,A.km,A.bd,A.h8,A.kk,A.ki,A.h1,A.cL,A.b2,A.h5,A.cB,A.S,A.h2,A.hm,A.iN,A.he,A.cF,A.ay,A.Q,A.jz,A.jy,A.f9,A.kd,A.kp,A.hs,A.U,A.jA,A.bA,A.jT,A.fG,A.ef,A.jU,A.h,A.fp,A.aB,A.au,A.hp,A.iD,A.fM,A.bp,A.is,A.hb,A.ff,A.ie,A.iK,A.iM,A.ic,A.b3,A.k7,A.kh,A.fl,A.iJ,A.eg,A.jp,A.eh,A.iQ,A.iR,A.iT,A.m1,A.j1,A.iZ,A.j_,A.j6,A.j3,A.j2,A.jb,A.ja,A.j7,A.jd,A.jl,A.jc,A.je,A.jf,A.jg,A.ji,A.jm,A.jn,A.jo,A.ey,A.jq,A.fY,A.jt,A.iU,A.iY,A.c3,A.bR,A.iI,A.jI,A.fn,A.hM,A.eS,A.ha,A.bU,A.hN,A.k8,A.cG,A.cD,A.jJ,A.dw,A.eR,A.hO,A.hQ,A.ai,A.ah,A.hX,A.X,A.cI,A.jQ,A.jV,A.bj,A.dg,A.hI,A.jD,A.aX,A.aW,A.dz,A.h6,A.eW,A.bV,A.eU,A.dv,A.dy,A.em,A.dA,A.eY,A.ax,A.dc,A.eX,A.ev,A.aP,A.co,A.fj,A.bX,A.bk,A.d2,A.cu,A.fL,A.f5,A.f6,A.f7,A.f3,A.fP,A.fh,A.iA,A.iw,A.ka,A.kb,A.d3])
q(J.fq,[J.dR,J.dT,J.dV,J.cY,J.cZ,J.cq,J.bB])
q(J.dV,[J.c0,J.H,A.c1,A.e1])
q(J.c0,[J.fI,J.c7,J.bC])
r(J.fr,A.ec)
r(J.ij,J.H)
q(J.cq,[J.dS,J.fs])
q(A.l,[A.cb,A.o,A.bH,A.ae,A.dO,A.bK,A.eo,A.h_,A.hn,A.cc])
q(A.cb,[A.cm,A.eE])
r(A.en,A.cm)
r(A.el,A.eE)
r(A.by,A.el)
q(A.R,[A.c_,A.bN,A.ft,A.fU,A.fN,A.h7,A.dW,A.f1,A.aO,A.bq,A.fT,A.bo,A.fd])
r(A.d4,A.z)
r(A.fc,A.d4)
q(A.o,[A.ac,A.dL,A.aR,A.dZ,A.a8])
q(A.ac,[A.cw,A.aC,A.c5,A.hd])
r(A.dK,A.bH)
r(A.cW,A.bK)
q(A.b4,[A.cJ,A.dd,A.de])
q(A.cJ,[A.a2,A.bQ])
r(A.cK,A.dd)
r(A.df,A.de)
r(A.bz,A.dI)
q(A.bJ,[A.dJ,A.ew])
r(A.cn,A.dJ)
q(A.bY,[A.fa,A.fb,A.fS,A.lj,A.ll,A.jv,A.ju,A.ky,A.k5,A.io,A.jC,A.ls,A.lt,A.iL,A.iX,A.l3,A.l4,A.kO,A.kE,A.kG,A.kv,A.lh,A.li,A.kH,A.kA,A.jL,A.jO,A.hL,A.hJ,A.hK,A.hT,A.hU,A.hV,A.hS,A.hW,A.hR,A.jR,A.jS,A.jW,A.kR,A.lm,A.ln,A.lr,A.kS,A.jF,A.hY,A.lv,A.kB,A.hZ,A.i4,A.kf,A.lp,A.l1,A.kW,A.kX])
q(A.fa,[A.iy,A.jw,A.jx,A.kj,A.id,A.jX,A.k1,A.k0,A.jZ,A.jY,A.k4,A.k3,A.k2,A.iP,A.iO,A.kU,A.ko,A.kn,A.ks,A.iW,A.jK,A.jN,A.i3,A.ib,A.ia,A.l0,A.kZ])
r(A.e6,A.bN)
q(A.fS,[A.fQ,A.cV])
q(A.a9,[A.bD,A.hc])
q(A.fb,[A.ik,A.lk,A.kz,A.l5,A.k6,A.ip,A.ke,A.jB,A.lb,A.l8,A.l9,A.la,A.kP,A.jM,A.jP,A.hP,A.kT,A.jE,A.jG,A.i_,A.i0,A.i1,A.i2,A.l2,A.kV,A.kY,A.l_])
r(A.d1,A.c1)
q(A.e1,[A.e0,A.ao])
q(A.ao,[A.er,A.et])
r(A.es,A.er)
r(A.c2,A.es)
r(A.eu,A.et)
r(A.aU,A.eu)
q(A.c2,[A.fB,A.fC])
q(A.aU,[A.fD,A.fE,A.fF,A.e2,A.e4,A.e5,A.aV])
r(A.ez,A.h7)
r(A.cz,A.h5)
r(A.bg,A.ew)
r(A.ep,A.bg)
q(A.ay,[A.fe,A.cU,A.fu])
q(A.fe,[A.f_,A.fy,A.fV])
q(A.Q,[A.hr,A.hq,A.dE,A.f4,A.fx,A.fw,A.fX,A.fW,A.fi])
r(A.f0,A.hr)
q(A.hq,[A.dD,A.fz])
r(A.da,A.f9)
r(A.fv,A.dW)
r(A.kc,A.kd)
q(A.aO,[A.bI,A.fk])
r(A.kr,A.iK)
r(A.kt,A.iM)
q(A.jT,[A.db,A.dG])
r(A.fZ,A.jp)
r(A.bW,A.h)
q(A.bW,[A.iS,A.j0,A.j5,A.j4,A.j9,A.j8,A.jh,A.js,A.jr,A.dC,A.eZ])
q(A.c3,[A.dX,A.bc])
r(A.fm,A.fn)
r(A.dx,A.X)
r(A.h3,A.bc)
q(A.fi,[A.hf,A.hh,A.hj])
q(A.fj,[A.hg,A.hi,A.hl])
r(A.hk,A.hl)
r(A.cr,A.bk)
q(A.bX,[A.e9,A.ea])
q(A.cu,[A.bn,A.c4])
q(A.f5,[A.fH,A.fK])
r(A.eQ,A.f6)
r(A.fA,A.f7)
r(A.fO,A.fA)
r(A.f8,A.fP)
r(A.ix,A.iw)
s(A.d4,A.c8)
s(A.eE,A.z)
s(A.er,A.z)
s(A.es,A.aA)
s(A.et,A.z)
s(A.eu,A.aA)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{f:"int",B:"double",aN:"num",m:"String",t:"bool",au:"Null",n:"List",F:"Object",bb:"Map",a1:"JSObject"},mangledNames:{},types:["~()","~(B,m)","a7<f>()","~(~())","f()","~(@)","f(f)","t()","t(m)","t(f)","t(aW)","@(@)","au(@)","au()","~(F?,F?)","@()","t(c3)","m(m)","f(+(f,f),+(f,f))","m()","m(f)","t(+(f,f,f,f))","f(aW,aW)","f(f,ap)","a7<bU>(m)","t(t)","t(cG)","t(cD)","@(m)","~(f,@)","au(F,c6)","m?(m)","f?(m)","t?(m)","a7<~>(f,ap)","t(ai)","t(ah)","l<+(ai,ah)>(ai)","+(ai,ah)(ah)","t(+(ai,ah))","~(f,f,fo,f,f)","@(@,m)","f(m{onError:f(m)?,radix:f?})","t(ax)","m(aW)","au(~())","f(aX,aX)","t(aX)","dF(m)","~(ap)","f(f,ax)","f(f,f)","a7<~>(ax?,m,ap?,dc?)","f(ax,ax)","~(f)","ap()","au(a1)","~(m)","f(f,aV)","~(B)","a7<~>(f)","a7<~>()","f(@,@)","bU([m?])","au(@,c6)"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti"),rttc:{"2;":(a,b)=>c=>c instanceof A.a2&&a.b(c.a)&&b.b(c.b),"2;mode,size":(a,b)=>c=>c instanceof A.bQ&&a.b(c.a)&&b.b(c.b),"3;":(a,b,c)=>d=>d instanceof A.cK&&a.b(d.a)&&b.b(d.b)&&c.b(d.c),"4;":a=>b=>b instanceof A.df&&A.va(a,b.a)}}
A.ru(v.typeUniverse,JSON.parse('{"bC":"c0","fI":"c0","c7":"c0","vA":"c1","H":{"n":["1"],"o":["1"],"a1":[],"l":["1"],"at":["1"]},"dR":{"t":[],"P":[]},"dT":{"P":[]},"dV":{"a1":[]},"c0":{"a1":[]},"fr":{"ec":[]},"ij":{"H":["1"],"n":["1"],"o":["1"],"a1":[],"l":["1"],"at":["1"]},"cl":{"N":["1"]},"cq":{"B":[],"aN":[],"aI":["aN"]},"dS":{"B":[],"f":[],"aN":[],"aI":["aN"],"P":[]},"fs":{"B":[],"aN":[],"aI":["aN"],"P":[]},"bB":{"m":[],"aI":["m"],"iv":[],"at":["@"],"P":[]},"cb":{"l":["2"]},"dH":{"N":["2"]},"cm":{"cb":["1","2"],"l":["2"],"l.E":"2"},"en":{"cm":["1","2"],"cb":["1","2"],"o":["2"],"l":["2"],"l.E":"2"},"el":{"z":["2"],"n":["2"],"cb":["1","2"],"o":["2"],"l":["2"]},"by":{"el":["1","2"],"z":["2"],"n":["2"],"cb":["1","2"],"o":["2"],"l":["2"],"z.E":"2","l.E":"2"},"c_":{"R":[]},"fc":{"z":["f"],"c8":["f"],"n":["f"],"o":["f"],"l":["f"],"z.E":"f","c8.E":"f"},"o":{"l":["1"]},"ac":{"o":["1"],"l":["1"]},"cw":{"ac":["1"],"o":["1"],"l":["1"],"l.E":"1","ac.E":"1"},"bG":{"N":["1"]},"bH":{"l":["2"],"l.E":"2"},"dK":{"bH":["1","2"],"o":["2"],"l":["2"],"l.E":"2"},"e_":{"N":["2"]},"aC":{"ac":["2"],"o":["2"],"l":["2"],"l.E":"2","ac.E":"2"},"ae":{"l":["1"],"l.E":"1"},"cy":{"N":["1"]},"dO":{"l":["2"],"l.E":"2"},"dP":{"N":["2"]},"bK":{"l":["1"],"l.E":"1"},"cW":{"bK":["1"],"o":["1"],"l":["1"],"l.E":"1"},"ee":{"N":["1"]},"dL":{"o":["1"],"l":["1"],"l.E":"1"},"dM":{"N":["1"]},"d4":{"z":["1"],"c8":["1"],"n":["1"],"o":["1"],"l":["1"]},"c5":{"ac":["1"],"o":["1"],"l":["1"],"l.E":"1","ac.E":"1"},"a2":{"cJ":[],"b4":[]},"bQ":{"cJ":[],"b4":[]},"cK":{"dd":[],"b4":[]},"df":{"de":[],"b4":[]},"dI":{"bb":["1","2"]},"bz":{"dI":["1","2"],"bb":["1","2"]},"eo":{"l":["1"],"l.E":"1"},"cE":{"N":["1"]},"dJ":{"bJ":["1"],"cv":["1"],"o":["1"],"l":["1"]},"cn":{"dJ":["1"],"bJ":["1"],"cv":["1"],"o":["1"],"l":["1"]},"e6":{"bN":[],"R":[]},"ft":{"R":[]},"fU":{"R":[]},"ex":{"c6":[]},"bY":{"cp":[]},"fa":{"cp":[]},"fb":{"cp":[]},"fS":{"cp":[]},"fQ":{"cp":[]},"cV":{"cp":[]},"fN":{"R":[]},"bD":{"a9":["1","2"],"ns":["1","2"],"bb":["1","2"],"a9.K":"1","a9.V":"2"},"aR":{"o":["1"],"l":["1"],"l.E":"1"},"bE":{"N":["1"]},"dZ":{"o":["1"],"l":["1"],"l.E":"1"},"bF":{"N":["1"]},"a8":{"o":["aB<1,2>"],"l":["aB<1,2>"],"l.E":"aB<1,2>"},"dY":{"N":["aB<1,2>"]},"cJ":{"b4":[]},"dd":{"b4":[]},"de":{"b4":[]},"dU":{"qv":[],"iv":[]},"eq":{"eb":[],"d0":[]},"h_":{"l":["eb"],"l.E":"eb"},"h0":{"N":["eb"]},"fR":{"d0":[]},"hn":{"l":["d0"],"l.E":"d0"},"ho":{"N":["d0"]},"d1":{"c1":[],"a1":[],"P":[]},"aV":{"aU":[],"ap":[],"z":["f"],"ao":["f"],"n":["f"],"aQ":["f"],"o":["f"],"a1":[],"a4":[],"at":["f"],"l":["f"],"aA":["f"],"P":[],"z.E":"f"},"c1":{"a1":[],"P":[]},"e1":{"a1":[],"a4":[]},"e0":{"lI":[],"a1":[],"a4":[],"P":[]},"ao":{"aQ":["1"],"a1":[],"a4":[],"at":["1"]},"c2":{"z":["B"],"ao":["B"],"n":["B"],"aQ":["B"],"o":["B"],"a1":[],"a4":[],"at":["B"],"l":["B"],"aA":["B"]},"aU":{"z":["f"],"ao":["f"],"n":["f"],"aQ":["f"],"o":["f"],"a1":[],"a4":[],"at":["f"],"l":["f"],"aA":["f"]},"fB":{"c2":[],"z":["B"],"ao":["B"],"n":["B"],"aQ":["B"],"o":["B"],"a1":[],"a4":[],"at":["B"],"l":["B"],"aA":["B"],"P":[],"z.E":"B"},"fC":{"c2":[],"z":["B"],"ao":["B"],"n":["B"],"aQ":["B"],"o":["B"],"a1":[],"a4":[],"at":["B"],"l":["B"],"aA":["B"],"P":[],"z.E":"B"},"fD":{"aU":[],"fo":[],"z":["f"],"ao":["f"],"n":["f"],"aQ":["f"],"o":["f"],"a1":[],"a4":[],"at":["f"],"l":["f"],"aA":["f"],"P":[],"z.E":"f"},"fE":{"aU":[],"lM":[],"z":["f"],"ao":["f"],"n":["f"],"aQ":["f"],"o":["f"],"a1":[],"a4":[],"at":["f"],"l":["f"],"aA":["f"],"P":[],"z.E":"f"},"fF":{"aU":[],"z":["f"],"ao":["f"],"n":["f"],"aQ":["f"],"o":["f"],"a1":[],"a4":[],"at":["f"],"l":["f"],"aA":["f"],"P":[],"z.E":"f"},"e2":{"aU":[],"m_":[],"z":["f"],"ao":["f"],"n":["f"],"aQ":["f"],"o":["f"],"a1":[],"a4":[],"at":["f"],"l":["f"],"aA":["f"],"P":[],"z.E":"f"},"e4":{"aU":[],"iH":[],"z":["f"],"ao":["f"],"n":["f"],"aQ":["f"],"o":["f"],"a1":[],"a4":[],"at":["f"],"l":["f"],"aA":["f"],"P":[],"z.E":"f"},"e5":{"aU":[],"z":["f"],"ao":["f"],"n":["f"],"aQ":["f"],"o":["f"],"a1":[],"a4":[],"at":["f"],"l":["f"],"aA":["f"],"P":[],"z.E":"f"},"h7":{"R":[]},"ez":{"bN":[],"R":[]},"cL":{"N":["1"]},"cc":{"l":["1"],"l.E":"1"},"b2":{"R":[]},"cz":{"h5":["1"]},"S":{"a7":["1"]},"bg":{"bJ":["1"],"lQ":["1"],"cv":["1"],"o":["1"],"l":["1"]},"ep":{"bg":["1"],"bJ":["1"],"lQ":["1"],"cv":["1"],"o":["1"],"l":["1"]},"cF":{"N":["1"]},"z":{"n":["1"],"o":["1"],"l":["1"]},"a9":{"bb":["1","2"]},"bJ":{"cv":["1"],"o":["1"],"l":["1"]},"ew":{"bJ":["1"],"cv":["1"],"o":["1"],"l":["1"]},"hc":{"a9":["m","@"],"bb":["m","@"],"a9.K":"m","a9.V":"@"},"hd":{"ac":["m"],"o":["m"],"l":["m"],"l.E":"m","ac.E":"m"},"f_":{"ay":["m","n<f>"],"ay.S":"m"},"hr":{"Q":["m","n<f>"]},"f0":{"Q":["m","n<f>"],"Q.T":"n<f>"},"hq":{"Q":["n<f>","m"]},"dD":{"Q":["n<f>","m"],"Q.T":"m"},"cU":{"ay":["n<f>","m"],"ay.S":"n<f>"},"dE":{"Q":["n<f>","m"],"Q.T":"m"},"f4":{"Q":["m","n<f>"],"Q.T":"n<f>"},"f9":{"be":["n<f>"]},"da":{"be":["n<f>"]},"fe":{"ay":["m","n<f>"]},"dW":{"R":[]},"fv":{"R":[]},"fu":{"ay":["F?","m"],"ay.S":"F?"},"fx":{"Q":["F?","m"],"Q.T":"m"},"fw":{"Q":["m","F?"],"Q.T":"F?"},"fy":{"ay":["m","n<f>"],"ay.S":"m"},"fz":{"Q":["n<f>","m"],"Q.T":"m"},"fV":{"ay":["m","n<f>"],"ay.S":"m"},"fX":{"Q":["m","n<f>"],"Q.T":"n<f>"},"fW":{"Q":["n<f>","m"],"Q.T":"m"},"dF":{"aI":["dF"]},"B":{"aN":[],"aI":["aN"]},"bA":{"aI":["bA"]},"f":{"aN":[],"aI":["aN"]},"n":{"o":["1"],"l":["1"]},"aN":{"aI":["aN"]},"eb":{"d0":[]},"m":{"aI":["m"],"iv":[]},"U":{"dF":[],"aI":["dF"]},"f1":{"R":[]},"bN":{"R":[]},"aO":{"R":[]},"bI":{"R":[]},"fk":{"bI":[],"R":[]},"bq":{"R":[]},"fT":{"bq":[],"R":[]},"bo":{"R":[]},"fd":{"R":[]},"fG":{"R":[]},"ef":{"R":[]},"fp":{"bq":[],"R":[]},"hp":{"c6":[]},"fM":{"N":["f"]},"bp":{"qy":[]},"hb":{"qt":[]},"lI":{"a4":[]},"q8":{"n":["f"],"o":["f"],"a4":[],"l":["f"]},"ap":{"n":["f"],"o":["f"],"a4":[],"l":["f"]},"qB":{"n":["f"],"o":["f"],"a4":[],"l":["f"]},"fo":{"n":["f"],"o":["f"],"a4":[],"l":["f"]},"m_":{"n":["f"],"o":["f"],"a4":[],"l":["f"]},"lM":{"n":["f"],"o":["f"],"a4":[],"l":["f"]},"iH":{"n":["f"],"o":["f"],"a4":[],"l":["f"]},"q6":{"n":["B"],"o":["B"],"a4":[],"l":["B"]},"q7":{"n":["B"],"o":["B"],"a4":[],"l":["B"]},"dX":{"c3":[]},"fm":{"fn":[]},"bc":{"c3":[]},"bj":{"lE":[],"cT":[]},"dv":{"cT":[]},"dy":{"lE":[],"cT":[]},"ev":{"cT":[]},"h3":{"bc":[],"c3":[]},"co":{"be":["aP"]},"fi":{"Q":["n<f>","aP"]},"fj":{"be":["n<f>"]},"hf":{"Q":["n<f>","aP"],"Q.T":"aP"},"hg":{"be":["n<f>"]},"hh":{"Q":["n<f>","aP"],"Q.T":"aP"},"hi":{"be":["n<f>"]},"hj":{"Q":["n<f>","aP"],"Q.T":"aP"},"hl":{"be":["n<f>"]},"hk":{"be":["n<f>"]},"cr":{"bk":[]},"bX":{"bk":[]},"d2":{"bk":[]},"e9":{"bX":["1"],"bk":[]},"ea":{"bX":["1"],"bk":[]},"cu":{"i8":[]},"bn":{"cu":[],"i8":[]},"c4":{"cu":[],"i8":[]},"fH":{"lH":[]},"fK":{"lH":[]},"eQ":{"nc":[]},"fO":{"lJ":[]},"f3":{"ed":[]},"f8":{"ed":[]},"fh":{"ed":[]},"f5":{"lH":[]},"f6":{"nc":[]},"f7":{"lJ":[]},"fA":{"lJ":[]},"fP":{"ed":[]}}'))
A.rt(v.typeUniverse,JSON.parse('{"d4":1,"eE":2,"ao":1,"ew":1}'))
var u={n:"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/",c:"Error handler must accept one Object or one Object and a StackTrace as arguments, and return a value of the returned future's type",u:"Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;",l:"Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->GetUserDataFolder()Ljava/lang/String;",i:"Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->HideBottomUIMenu()V",k:"Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->NeedLoadCacheLib()Z",x:"Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;",A:"Ljava/lang/StringBuilder;->toString()Ljava/lang/String;"}
var t=(function rtii(){var s=A.cg
return{W:s("bU"),cH:s("eS"),A:s("dz"),fk:s("eW"),gf:s("dA"),as:s("eX"),I:s("ax"),eh:s("eY"),dx:s("bX<i8>"),eq:s("bX<cu>"),n:s("b2"),bB:s("cU"),B:s("dG"),e8:s("aI<@>"),U:s("cn<m>"),D:s("bA"),O:s("o<@>"),C:s("R"),Z:s("cp"),eT:s("a7<~>(f,ap)"),bM:s("l<B>"),hf:s("l<@>"),hb:s("l<f>"),Y:s("H<ax>"),Q:s("H<n<F>>"),q:s("H<n<f>>"),f:s("H<F>"),u:s("H<+(f,f)>"),ba:s("H<+(f,f,f,f)>"),s:s("H<m>"),a:s("H<ap>"),cO:s("H<h6>"),cs:s("H<aW>"),gI:s("H<aX>"),b8:s("H<cD>"),gS:s("H<ah>"),bS:s("H<ai>"),gu:s("H<cG>"),aK:s("H<dg>"),gn:s("H<@>"),t:s("H<f>"),aP:s("at<@>"),T:s("dT"),m:s("a1"),cj:s("bC"),aU:s("aQ<@>"),gA:s("cr"),J:s("n<n<f>>"),fS:s("n<aV>"),dy:s("n<m>"),j:s("n<@>"),L:s("n<f>"),gs:s("bb<m,F>"),aH:s("bb<m,ap>"),d1:s("bb<m,@>"),eO:s("bb<@,@>"),dv:s("aC<m,m>"),bt:s("aC<m,f>"),h:s("d1"),d4:s("c2"),eB:s("aU"),dn:s("ao<@>"),bm:s("aV"),P:s("au"),K:s("F"),bl:s("bc"),aw:s("d2<cr>"),eZ:s("e9<bn>"),bL:s("ea<c4>"),G:s("bI"),gT:s("vD"),bQ:s("+()"),bz:s("+(ai,ah)"),R:s("+(f,f)"),fC:s("+(f,f,f,f)"),cz:s("eb"),b5:s("d3"),bJ:s("c5<m>"),c5:s("c5<f>"),eb:s("cv<bj>"),cJ:s("cv<f>"),E:s("be<aP>"),l:s("c6"),N:s("m"),dG:s("m(m)"),h9:s("cw<f>"),dm:s("P"),c:s("bN"),p:s("ap"),ak:s("c7"),d0:s("bq"),gY:s("ae<aX>"),ez:s("cz<~>"),d:s("U"),gg:s("em"),v:s("aW"),_:s("S<@>"),cd:s("S<~>"),dQ:s("ha"),x:s("aX"),e1:s("cD"),di:s("ep<bj>"),fF:s("dc"),fv:s("ah"),aW:s("ai"),c2:s("cG"),bA:s("cc<+(f,f,f)>"),y:s("t"),al:s("t(F)"),fp:s("t(aX)"),i:s("B"),z:s("@"),fO:s("@()"),w:s("@(F)"),V:s("@(F,c6)"),S:s("f"),e4:s("f(m)"),eH:s("a7<au>?"),fL:s("a7<~>()?"),r:s("H<F?>?"),an:s("a1?"),hc:s("n<ap>?"),bE:s("n<@>?"),dE:s("aV?"),X:s("F?"),dk:s("m?"),F:s("cB<@,@>?"),g:s("he?"),b:s("t?"),e:s("t()?"),cD:s("B?"),h6:s("f?"),ck:s("f(m)?"),cg:s("aN?"),k:s("~(B,m)?"),o:s("aN"),H:s("~"),M:s("~()"),cA:s("~(m,@)"),cl:s("~(f,@)")}})();(function constants(){var s=hunkHelpers.makeConstList
B.d5=J.fq.prototype
B.b=J.H.prototype
B.d6=J.dR.prototype
B.a=J.dS.prototype
B.w=J.cq.prototype
B.e=J.bB.prototype
B.d7=J.bC.prototype
B.d8=J.dV.prototype
B.Y=A.e0.prototype
B.D=A.e2.prototype
B.j=A.e4.prototype
B.d=A.aV.prototype
B.aB=J.fI.prototype
B.Z=J.c7.prototype
B.aE=new A.X("invalidApk","Patched DEX failed library-loader verification",null)
B.aF=new A.X("unsupportedApk","Original game certificate not found in APK signing material",null)
B.aG=new A.X("unsupportedApk","Missing game native library",null)
B.aH=new A.X("unsupportedApk","Mixed native versions",null)
B.aI=new A.X("unsupportedApk","Invalid Application inheritance chain",null)
B.aJ=new A.X("unsupportedApk","Missing AndroidManifest.xml or assets/dynamic.rsb.smf",null)
B.aK=new A.X("unsupportedApk","Missing lib/armeabi-v7a/libSrc.so and lib/arm64-v8a/libSrc.so",null)
B.aL=new A.X("unsupportedApk","Application wrapper has external type dependencies",null)
B.y=new A.X("invalidApk",null,null)
B.aM=new A.X("invalidOutputName",null,null)
B.J=new A.X("invalidSigningBackup",null,null)
B.aN=new A.X("missingLevelSlot",null,null)
B.a_=new A.X("operationFailed",null,null)
B.aO=new A.X("outputExists",null,null)
B.a0=new A.X("signing",null,null)
B.Q=new A.X("unsupportedApk",null,null)
B.z=new A.X("unsupportedBrowser",null,null)
B.aP=new A.X("invalidApk","Committed output size mismatch",null)
B.aQ=new A.X("unsupportedApk","Cannot preserve normal game updates: the selected APK already pins libSrc.so, but its binding patch cannot be verified",null)
B.a1=new A.dw(null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
B.aR=new A.dw(null,null,null,null,null,null,0,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
B.E=new A.bV("browser-opfs","nameOutput",null)
B.a2=new A.dA(null,null)
B.aS=new A.dD(!1,127)
B.aT=new A.dD(!0,127)
B.F=new A.f0(127)
B.aW=new A.dE(!1)
B.aU=new A.cU(B.aW)
B.aX=new A.dE(!0)
B.aV=new A.cU(B.aX)
B.n=new A.dG(0,"littleEndian")
B.G=new A.dG(1,"bigEndian")
B.k=new A.eR()
B.a3=new A.f_()
B.a4=new A.f4()
B.a5=new A.dM(A.cg("dM<0&>"))
B.A=new A.ff()
B.i=new A.ff()
B.H=new A.fp()
B.a6=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.aY=function() {
  var toStringFunction = Object.prototype.toString;
  function getTag(o) {
    var s = toStringFunction.call(o);
    return s.substring(8, s.length - 1);
  }
  function getUnknownTag(object, tag) {
    if (/^HTML[A-Z].*Element$/.test(tag)) {
      var name = toStringFunction.call(object);
      if (name == "[object Object]") return null;
      return "HTMLElement";
    }
  }
  function getUnknownTagGenericBrowser(object, tag) {
    if (object instanceof HTMLElement) return "HTMLElement";
    return getUnknownTag(object, tag);
  }
  function prototypeForTag(tag) {
    if (typeof window == "undefined") return null;
    if (typeof window[tag] == "undefined") return null;
    var constructor = window[tag];
    if (typeof constructor != "function") return null;
    return constructor.prototype;
  }
  function discriminator(tag) { return null; }
  var isBrowser = typeof HTMLElement == "function";
  return {
    getTag: getTag,
    getUnknownTag: isBrowser ? getUnknownTagGenericBrowser : getUnknownTag,
    prototypeForTag: prototypeForTag,
    discriminator: discriminator };
}
B.b2=function(getTagFallback) {
  return function(hooks) {
    if (typeof navigator != "object") return hooks;
    var userAgent = navigator.userAgent;
    if (typeof userAgent != "string") return hooks;
    if (userAgent.indexOf("DumpRenderTree") >= 0) return hooks;
    if (userAgent.indexOf("Chrome") >= 0) {
      function confirm(p) {
        return typeof window == "object" && window[p] && window[p].name == p;
      }
      if (confirm("Window") && confirm("HTMLElement")) return hooks;
    }
    hooks.getTag = getTagFallback;
  };
}
B.aZ=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.b1=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Firefox") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "GeoGeolocation": "Geolocation",
    "Location": "!Location",
    "WorkerMessageEvent": "MessageEvent",
    "XMLDocument": "!Document"};
  function getTagFirefox(o) {
    var tag = getTag(o);
    return quickMap[tag] || tag;
  }
  hooks.getTag = getTagFirefox;
}
B.b0=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Trident/") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "HTMLDDElement": "HTMLElement",
    "HTMLDTElement": "HTMLElement",
    "HTMLPhraseElement": "HTMLElement",
    "Position": "Geoposition"
  };
  function getTagIE(o) {
    var tag = getTag(o);
    var newTag = quickMap[tag];
    if (newTag) return newTag;
    if (tag == "Object") {
      if (window.DataView && (o instanceof window.DataView)) return "DataView";
    }
    return tag;
  }
  function prototypeForTagIE(tag) {
    var constructor = window[tag];
    if (constructor == null) return null;
    return constructor.prototype;
  }
  hooks.getTag = getTagIE;
  hooks.prototypeForTag = prototypeForTagIE;
}
B.b_=function(hooks) {
  var getTag = hooks.getTag;
  var prototypeForTag = hooks.prototypeForTag;
  function getTagFixed(o) {
    var tag = getTag(o);
    if (tag == "Document") {
      if (!!o.xmlVersion) return "!Document";
      return "!HTMLDocument";
    }
    return tag;
  }
  function prototypeForTagFixed(tag) {
    if (tag == "Document") return null;
    return prototypeForTag(tag);
  }
  hooks.getTag = getTagFixed;
  hooks.prototypeForTag = prototypeForTagFixed;
}
B.a7=function(hooks) { return hooks; }

B.q=new A.fu()
B.b3=new A.fy()
B.b4=new A.fG()
B.t=new A.iC()
B.R=new A.fV()
B.o=new A.fX()
B.u=new A.iN()
B.b5=new A.hf()
B.a8=new A.hh()
B.r=new A.hj()
B.K=new A.hp()
B.b6=new A.kr()
B.b7=new A.kt()
B.b8=new A.bA(0)
B.b9=new A.bA(25e3)
B.ba=new A.h("Truncated APK",null,null)
B.a9=new A.h("Invalid prototype index",null,null)
B.bb=new A.h("Invalid string index",null,null)
B.bc=new A.h("\u6682\u4e0d\u652f\u6301\u542b\u56fe\u50cf\u6570\u636e\u7684 Packages RSG",null,null)
B.bd=new A.h("Truncated ZIP extra field",null,null)
B.be=new A.h("\u65e0\u6548\u7684 RSB RSG \u8868",null,null)
B.bf=new A.h("AXML UTF-8 string too long",null,null)
B.bg=new A.h("RSB RSG \u6570\u636e\u91cd\u53e0",null,null)
B.aa=new A.h("Invalid method index",null,null)
B.bh=new A.h("ZIP64 APK archives are unsupported",null,null)
B.bi=new A.h("APK signing block sizes differ",null,null)
B.bj=new A.h("DEX map/id-table mismatch",null,null)
B.bk=new A.h("Truncated APK slice",null,null)
B.bl=new A.h("Unsupported Application class",null,null)
B.bm=new A.h("Invalid AXML chunk",null,null)
B.bn=new A.h("Missing ZIP end record",null,null)
B.bo=new A.h("DEX class field index",null,null)
B.bp=new A.h("Invalid Huffman code length",null,null)
B.bq=new A.h("Packages \u89e3\u538b\u957f\u5ea6\u4e0e RSG \u5934\u4e0d\u4e00\u81f4",null,null)
B.br=new A.h("Invalid AXML attributes",null,null)
B.bs=new A.h("Invalid Web Crypto RSA parameter",null,null)
B.bt=new A.h("Duplicate DEX class",null,null)
B.bu=new A.h("Multiple AXML string pools",null,null)
B.bv=new A.h("RSB \u540d\u79f0\u7f3a\u5c11\u7ed3\u675f\u6807\u8bb0",null,null)
B.bw=new A.h("Incomplete AXML",null,null)
B.bx=new A.h("DEX ULEB128 overflow",null,null)
B.by=new A.h("DEX id table bounds",null,null)
B.bz=new A.h("RSG \u672a\u6309 4096 \u5b57\u8282\u5bf9\u9f50",null,null)
B.bA=new A.h("APK RSA private key does not match public key",null,null)
B.bB=new A.h("dynamic \u5fc5\u987b\u5305\u542b\u552f\u4e00\u7684 Packages RSG",null,null)
B.bC=new A.h("Unexpected data in ZIP directory",null,null)
B.S=new A.h("Invalid AXML string index",null,null)
B.bD=new A.h("APK central directory exceeds the supported 64 MiB limit",null,null)
B.bE=new A.h("DEX method owner/prototype mismatch",null,null)
B.bF=new A.h("Invalid DEX map",null,null)
B.ab=new A.h("DEX catch address",null,null)
B.bG=new A.h("Invalid field index",null,null)
B.ac=new A.h("DEX method handle alignment",null,null)
B.bH=new A.h("Stored ZIP sizes differ",null,null)
B.ad=new A.h("DEX string length",null,null)
B.bI=new A.h("DEX size, header or byte order",null,null)
B.bJ=new A.h("Too many APK entries; ZIP64 is unsupported",null,null)
B.T=new A.h("DEX parameter list bounds",null,null)
B.bK=new A.h("DEX SLEB128 overflow",null,null)
B.bL=new A.h("DEX SHA1 mismatch",null,null)
B.bM=new A.h("\u65e0\u6548\u7684 RSB AutoPool \u8868",null,null)
B.bN=new A.h("\u65e0\u6548\u7684 Packages \u8def\u5f84\u7d22\u5f15\u8fb9\u754c",null,null)
B.bO=new A.h("Packages \u6587\u4ef6\u7d22\u5f15\u957f\u5ea6\u4e0d\u4e00\u81f4",null,null)
B.ae=new A.h("Invalid DEX method handle",null,null)
B.bP=new A.h("Invalid output-name counters",null,null)
B.bQ=new A.h("Invalid certificate DER length",null,null)
B.bR=new A.h("DEX data section bounds",null,null)
B.bS=new A.h("\u65e0\u6548\u7684 Zstandard \u5e27\u63cf\u8ff0\u7b26",null,null)
B.bT=new A.h("Invalid or oversized ZIP central directory",null,null)
B.bV=new A.h("Packages \u6587\u4ef6\u7d22\u5f15\u622a\u65ad",null,null)
B.bU=new A.h("Packages \u8def\u5f84\u7d22\u5f15\u622a\u65ad",null,null)
B.bW=new A.h("Nonempty zero-size table",null,null)
B.bX=new A.h("Invalid APK range",null,null)
B.bY=new A.h("Application string is shared",null,null)
B.bZ=new A.h("Truncated AXML",null,null)
B.c_=new A.h("DEX class method count",null,null)
B.U=new A.h("Invalid modified UTF8",null,null)
B.c0=new A.h("Invalid APK write range",null,null)
B.af=new A.h("DEX class interface list bounds",null,null)
B.c1=new A.h("Missing classic DEX header",null,null)
B.c2=new A.h("RSB RSG \u8868\u4e0e\u6570\u636e\u91cd\u53e0",null,null)
B.c3=new A.h("DEX link section bounds",null,null)
B.c4=new A.h("Overlapping ZIP local entries",null,null)
B.c5=new A.h("Signed APK would require ZIP64",null,null)
B.c6=new A.h("Unterminated DEX SLEB128",null,null)
B.c7=new A.h("Unterminated DEX ULEB128",null,null)
B.c8=new A.h("ZIP64 or multi-disk entries are unsupported",null,null)
B.c9=new A.h("Packages \u8def\u5f84\u524d\u7f00\u8df3\u8f6c\u8d8a\u754c",null,null)
B.ca=new A.h("Invalid DEX map entry",null,null)
B.cb=new A.h("Overlapping DEX method code",null,null)
B.cc=new A.h("Truncated OPFS APK",null,null)
B.cd=new A.h("Invalid AXML string table",null,null)
B.ce=new A.h("Truncated AXML string pool",null,null)
B.cf=new A.h("Invalid X.509 certificate",null,null)
B.cg=new A.h("Invalid output-name counter range",null,null)
B.ch=new A.h("Unsupported APK signing identity",null,null)
B.l=new A.h("Invalid type index",null,null)
B.ci=new A.h("Invalid APK signing certificate",null,null)
B.cj=new A.h("Application must be a string",null,null)
B.ck=new A.h("Invalid output-name counter",null,null)
B.cl=new A.h("Invalid AXML UTF-16 string",null,null)
B.cm=new A.h("DEX class field count",null,null)
B.cn=new A.h("\u4ec5\u652f\u6301\u539f\u59cb RSB\uff1b\u8bf7\u63d0\u4f9b\u4ee5 1bsr \u5f00\u5934\u7684 dynamic",null,null)
B.v=new A.h("Invalid DEX data offset",null,null)
B.co=new A.h("Truncated AXML string length",null,null)
B.cp=new A.h("Invalid ZIP central directory entry",null,null)
B.cq=new A.h("DEX Adler32 mismatch",null,null)
B.cr=new A.h("\u65e0\u6548\u7684 Packages RSG \u5934",null,null)
B.cs=new A.h("Incomplete Huffman table",null,null)
B.ct=new A.h("Non-canonical certificate DER",null,null)
B.ag=new A.h("APK exceeds the supported non-ZIP64 size",null,null)
B.cu=new A.h("Signing backup exceeds size limit",null,null)
B.cv=new A.h("\u65e0\u6548\u7684 Zstandard \u5757\u7c7b\u578b",null,null)
B.cw=new A.h("Multi-disk APK archives are unsupported",null,null)
B.cx=new A.h("ZIP entry payload is out of bounds",null,null)
B.cy=new A.h("Invalid APK RSA parameters",null,null)
B.cz=new A.h("Truncated AXML length",null,null)
B.ah=new A.h("DEX catch handler count",null,null)
B.cA=new A.h("DEX prototype shorty mismatch",null,null)
B.cB=new A.h("ZIP64 local entries are unsupported",null,null)
B.cC=new A.h("Truncated APK plan source",null,null)
B.cD=new A.h("Invalid X.509 certificate fields",null,null)
B.ai=new A.h("DEX try item bounds or handler",null,null)
B.aj=new A.h("DEX code padding",null,null)
B.cE=new A.h("Packages 0x102 \u6570\u636e\u4e0d\u662f Zstandard \u5e27",null,null)
B.cF=new A.h("Invalid APK signing block size",null,null)
B.cG=new A.h("Invalid extractNativeLibs attribute",null,null)
B.cH=new A.h("Invalid APK certificate signature",null,null)
B.cI=new A.h("Truncated ZIP directory",null,null)
B.cJ=new A.h("Invalid or shared ZIP local record",null,null)
B.cK=new A.h("APK certificate and RSA key do not match",null,null)
B.cL=new A.h("DEX map/header mismatch",null,null)
B.cM=new A.h("Invalid APK plan range",null,null)
B.ak=new A.h("Invalid APK read range",null,null)
B.cN=new A.h("Expected binary AndroidManifest.xml",null,null)
B.cO=new A.h("APK v2 field exceeds uint32",null,null)
B.al=new A.h("DEX catch type count",null,null)
B.cP=new A.h("Duplicate DEX method definition",null,null)
B.cQ=new A.h("Oversubscribed Huffman table",null,null)
B.cR=new A.h("Invalid ZIP extra field length",null,null)
B.cS=new A.h("Encrypted ZIP entries are unsupported",null,null)
B.am=new A.h("Truncated signing certificate",null,null)
B.cT=new A.h("Packages AutoPool \u957f\u5ea6\u4e0d\u4e00\u81f4",null,null)
B.cU=new A.h("APK is not a ZIP archive",null,null)
B.cV=new A.h("Unsupported APK certificate signature",null,null)
B.cW=new A.h("Missing AXML strings",null,null)
B.cX=new A.h("ZIP name or extra field is too large",null,null)
B.B=new A.h("RSB \u8d44\u6e90\u5927\u5c0f\u8d85\u51fa 32 \u4f4d\u683c\u5f0f\u8303\u56f4",null,null)
B.cY=new A.h("Invalid AXML UTF-8 string",null,null)
B.c=new A.h("Truncated DEX item",null,null)
B.cZ=new A.h("ZIP64 extra fields are unsupported",null,null)
B.d_=new A.h("DEX code item bounds",null,null)
B.d0=new A.h("Invalid APK RSA key",null,null)
B.d1=new A.h("\u65e0\u6548\u7684 Packages \u6570\u636e\u8fb9\u754c\u6216\u5bf9\u9f50",null,null)
B.d2=new A.h("RSB AutoPool \u8868\u4e0e\u6570\u636e\u91cd\u53e0",null,null)
B.d3=new A.h("Overlapping DEX id tables",null,null)
B.d4=new A.h("Manifest round-trip verification failed",null,null)
B.d9=new A.fw(null)
B.da=new A.fx(null)
B.db=new A.fz(!1,255)
B.dc=s([0],t.t)
B.x=s([82,9,106,213,48,54,165,56,191,64,163,158,129,243,215,251,124,227,57,130,155,47,255,135,52,142,67,68,196,222,233,203,84,123,148,50,166,194,35,61,238,76,149,11,66,250,195,78,8,46,161,102,40,217,36,178,118,91,162,73,109,139,209,37,114,248,246,100,134,104,152,22,212,164,92,204,93,101,182,146,108,112,72,80,253,237,185,218,94,21,70,87,167,141,157,132,144,216,171,0,140,188,211,10,247,228,88,5,184,179,69,6,208,44,30,143,202,63,15,2,193,175,189,3,1,19,138,107,58,145,17,65,79,103,220,234,151,242,207,206,240,180,230,115,150,172,116,34,231,173,53,133,226,249,55,232,28,117,223,110,71,241,26,113,29,41,197,137,111,183,98,14,170,24,190,27,252,86,62,75,198,210,121,32,154,219,192,254,120,205,90,244,31,221,168,51,136,7,199,49,177,18,16,89,39,128,236,95,96,81,127,169,25,181,74,13,45,229,122,159,147,201,156,239,160,224,59,77,174,42,245,176,200,235,187,60,131,83,153,97,23,43,4,126,186,119,214,38,225,105,20,99,85,33,12,125],t.t)
B.V=s([0,1,2,4],t.t)
B.an=s([0,2,4,8],t.t)
B.L=s([0,512,768],t.t)
B.de=s([1],t.t)
B.dg=s([1280,1344,1376],t.t)
B.dm=s([18,16,15,0],t.t)
B.f2=new A.cI("4.3.0","arm64-v8a",101759568,"a16dd0b856223b5760f0844231b89b9e9fa4289541daaeb2db9b9160fc542967","0ff95a6e74f8589bfed58e848e5b351d9a16c7e5deb3114a6224bdcc898b975c","d1c7a18400e7a2bef4dcfff282cfcf80ed421723",36760164)
B.f3=new A.cI("4.3.0","armeabi-v7a",65597240,"51bc1ea3290e123e120f4b8ea45d6aafe7a0782f2d2accb582020542279a42ad","333225608eb6b7585c495d8581b5afeb41411aabc84dbd3280087bc6b61c9f74","ea4d73a113a8a9fde09af915e435c7cca207c1fe",16538376)
B.f4=new A.cI("4.3.2","arm64-v8a",104534176,"6c33c8f241730b8fe004122be8ab5aa239b1138b609bbd8819e4e8f12a6273ec","bcc0dc8b52a0cce5daa383028817d3dcec5804b8ff80304afe5f3338d928a9ae","d5c3aa46f6cf1a64819fe659b0e6b145ee46c6a4",37565648)
B.f1=new A.cI("4.3.2","armeabi-v7a",67524296,"0678c80fb5cc2f7d574c9bd3467f8d5e38ec5de3b1c0067bccb7593b48bafdf9","1f62365aabdc790bb6fff1e2674e46bfb5300c5ee892850f915cdaf25a791bdb","41ca94c62634dfb50b1e7dd14ea7b19b4addbf01",16936376)
B.dn=s([B.f2,B.f3,B.f4,B.f1],A.cg("H<cI>"))
B.dp=s([1,4,8],t.t)
B.dq=s([0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0],t.t)
B.dr=s([0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,16,17,17,18,18,19,19,20,20,20,20,21,21,21,21,22,22,22,22,22,22,22,22,23,23,23,23,23,23,23,23,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24],t.t)
B.du=s([0,1,2,3,4,5,6,7,8,10,12,14,16,20,24,28,32,40,48,56,64,80,96,112,128,160,192,224,0],t.t)
B.dw=s([0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,2,3,7],t.t)
B.dx=s([7,12,17,22,7,12,17,22,7,12,17,22,7,12,17,22,5,9,14,20,5,9,14,20,5,9,14,20,5,9,14,20,4,11,16,23,4,11,16,23,4,11,16,23,4,11,16,23,6,10,15,21,6,10,15,21,6,10,15,21,6,10,15,21],t.t)
B.ap=s([35,31,52],t.t)
B.eC=new A.a2(56,4)
B.eD=new A.a2(64,4)
B.eE=new A.a2(72,12)
B.eF=new A.a2(80,8)
B.eG=new A.a2(88,8)
B.eH=new A.a2(96,32)
B.dy=s([B.eC,B.eD,B.eE,B.eF,B.eG,B.eH],t.u)
B.aq=s([43,11,5,1],t.t)
B.ds=s([264,16],t.f)
B.dR=s([99,"Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->DEBUG:Z"],t.f)
B.dB=s([538,"Activity"],t.f)
B.dE=s([56,7],t.f)
B.el=s([26,"onCreate."],t.f)
B.e_=s([8305,"Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I",2],t.f)
B.e2=s([375,"Lcom/talkweb/twOfflineSdk/TwOfflineSDK;->onCreate(Landroid/app/Activity;)V",16],t.f)
B.dv=s([629,"Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V",16],t.f)
B.dz=s([372,u.i,16],t.f)
B.dC=s([B.ds,B.dR,B.dB,B.dE,B.el,B.e_,B.e2,B.dv,B.dz],t.Q)
B.dG=s([0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,1,2,2,3,3,4,4,5,7,8,9,10,11,12,13,14,15,16],t.t)
B.dI=s([1,2,4,8,16,32,64,128,27,54,108,216,171,77,154,47,94,188,99,198,151,53,106,212,179,125,250,239,197,145],t.t)
B.dJ=s([6,5,6],t.t)
B.dM=s([8,9,10,10],t.t)
B.dP=s([0,1,2,3,4,6,8,12,16,24,32,48,64,96,128,192,256,384,512,768,1024,1536,2048,3072,4096,6144,8192,12288,16384,24576],t.t)
B.dQ=s([9,8,9],t.t)
B.N=s([0,473195,504333,520860,55e4,7e5,75e4,83e4],t.t)
B.dS=s([0,1,2,3,4,4,5,5,6,6,6,6,7,7,7,7,8,8,8,8,8,8,8,8,9,9,9,9,9,9,9,9,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,0,0,16,17,18,18,19,19,20,20,20,20,21,21,21,21,22,22,22,22,22,22,22,22,23,23,23,23,23,23,23,23,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,28,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29,29],t.t)
B.dT=s([0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,18,20,22,24,28,32,40,48,64,128,256,512,1024,2048,4096,8192,16384,32768,65536],t.t)
B.dW=s([0,1,2,3,4,5,6,7,8,8,9,9,10,10,11,11,12,12,12,12,13,13,13,13,14,14,14,14,15,15,15,15,16,16,16,16,16,16,16,16,17,17,17,17,17,17,17,17,18,18,18,18,18,18,18,18,19,19,19,19,19,19,19,19,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,22,22,22,22,22,22,22,22,22,22,22,22,22,22,22,22,23,23,23,23,23,23,23,23,23,23,23,23,23,23,23,23,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,24,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,25,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,26,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,27,28],t.t)
B.dX=s([1116352408,1899447441,3049323471,3921009573,961987163,1508970993,2453635748,2870763221,3624381080,310598401,607225278,1426881987,1925078388,2162078206,2614888103,3248222580,3835390401,4022224774,264347078,604807628,770255983,1249150122,1555081692,1996064986,2554220882,2821834349,2952996808,3210313671,3336571891,3584528711,113926993,338241895,666307205,773529912,1294757372,1396182291,1695183700,1986661051,2177026350,2456956037,2730485921,2820302411,3259730800,3345764771,3516065817,3600352804,4094571909,275423344,430227734,506948616,659060556,883997877,958139571,1322822218,1537002063,1747873779,1955562222,2024104815,2227730452,2361852424,2428436474,2756734187,3204031479,3329325298],t.t)
B.W=s([0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13],t.t)
B.C=s([1,2,4,8,16,32,64,128,256,512,1024,2048,4096,8192,16384,32768,65536,131072,262144,524288,1048576,2097152,4194304,8388608,16777216,33554432,67108864,134217728,268435456,536870912,1073741824,2147483648,4294967296],t.t)
B.dY=s([1,1,1,1,1,1,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,-1,-1,-1,-1,-1],t.t)
B.dV=s([34,"Ljava/lang/StringBuilder;"],t.f)
B.dU=s([4208,"Ljava/lang/StringBuilder;-><init>()V",0],t.f)
B.e6=s([4208,u.l,7],t.f)
B.dt=s([268],t.f)
B.au=s([8302,u.x,16],t.f)
B.M=s([12],t.f)
B.dO=s([282,"/libSrc.so"],t.f)
B.dN=s([4206,u.A,0],t.f)
B.eq=s([290,"Ljava/io/File;"],t.f)
B.ei=s([8304,"Ljava/io/File;-><init>(Ljava/lang/String;)V",1],t.f)
B.e9=s([4206,"Ljava/io/File;->exists()Z",1],t.f)
B.ao=s([10],t.f)
B.dA=s([4626],t.f)
B.dF=s([57,3],t.f)
B.ar=s([527],t.f)
B.eo=s([4208,"Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->GetCurrentVersionCode()Ljava/lang/String;",7],t.f)
B.dL=s([786],t.f)
B.dj=s([8302,"Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->getPreferences(I)Landroid/content/SharedPreferences;",55],t.f)
B.df=s([1036],t.f)
B.di=s([1306,"HotUpdateSOHostVersionCode"],t.f)
B.dH=s([1562,""],t.f)
B.e4=s([12402,"Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;",1620],t.f)
B.dh=s([1292],t.f)
B.eh=s([4206,"Ljava/lang/String;->isEmpty()Z",0],t.f)
B.dk=s([1546],t.f)
B.dl=s([1593,9],t.f)
B.eb=s([8302,"Ljava/lang/String;->equals(Ljava/lang/Object;)Z",80],t.f)
B.dD=s([56,3],t.f)
B.dK=s([783],t.f)
B.ec=s([12400,"Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->InvalidateHotUpdateSO(Ljava/io/File;Landroid/content/SharedPreferences;)V",1047],t.f)
B.dZ=s([B.dV,B.dU,B.e6,B.dt,B.au,B.M,B.dO,B.au,B.M,B.dN,B.M,B.eq,B.ei,B.e9,B.ao,B.dA,B.dF,B.ar,B.eo,B.M,B.dL,B.dj,B.df,B.di,B.dH,B.e4,B.dh,B.eh,B.dk,B.dl,B.eb,B.ao,B.dD,B.dK,B.ec,B.ar],t.Q)
B.f=s([1353184337,1399144830,3282310938,2522752826,3412831035,4047871263,2874735276,2466505547,1442459680,4134368941,2440481928,625738485,4242007375,3620416197,2151953702,2409849525,1230680542,1729870373,2551114309,3787521629,41234371,317738113,2744600205,3338261355,3881799427,2510066197,3950669247,3663286933,763608788,3542185048,694804553,1154009486,1787413109,2021232372,1799248025,3715217703,3058688446,397248752,1722556617,3023752829,407560035,2184256229,1613975959,1165972322,3765920945,2226023355,480281086,2485848313,1483229296,436028815,2272059028,3086515026,601060267,3791801202,1468997603,715871590,120122290,63092015,2591802758,2768779219,4068943920,2997206819,3127509762,1552029421,723308426,2461301159,4042393587,2715969870,3455375973,3586000134,526529745,2331944644,2639474228,2689987490,853641733,1978398372,971801355,2867814464,111112542,1360031421,4186579262,1023860118,2919579357,1186850381,3045938321,90031217,1876166148,4279586912,620468249,2548678102,3426959497,2006899047,3175278768,2290845959,945494503,3689859193,1191869601,3910091388,3374220536,0,2206629897,1223502642,2893025566,1316117100,4227796733,1446544655,517320253,658058550,1691946762,564550760,3511966619,976107044,2976320012,266819475,3533106868,2660342555,1338359936,2720062561,1766553434,370807324,179999714,3844776128,1138762300,488053522,185403662,2915535858,3114841645,3366526484,2233069911,1275557295,3151862254,4250959779,2670068215,3170202204,3309004356,880737115,1982415755,3703972811,1761406390,1676797112,3403428311,277177154,1076008723,538035844,2099530373,4164795346,288553390,1839278535,1261411869,4080055004,3964831245,3504587127,1813426987,2579067049,4199060497,577038663,3297574056,440397984,3626794326,4019204898,3343796615,3251714265,4272081548,906744984,3481400742,685669029,646887386,2764025151,3835509292,227702864,2613862250,1648787028,3256061430,3904428176,1593260334,4121936770,3196083615,2090061929,2838353263,3004310991,999926984,2809993232,1852021992,2075868123,158869197,4095236462,28809964,2828685187,1701746150,2129067946,147831841,3873969647,3650873274,3459673930,3557400554,3598495785,2947720241,824393514,815048134,3227951669,935087732,2798289660,2966458592,366520115,1251476721,4158319681,240176511,804688151,2379631990,1303441219,1414376140,3741619940,3820343710,461924940,3089050817,2136040774,82468509,1563790337,1937016826,776014843,1511876531,1389550482,861278441,323475053,2355222426,2047648055,2383738969,2302415851,3995576782,902390199,3991215329,1018251130,1507840668,1064563285,2043548696,3208103795,3939366739,1537932639,342834655,2262516856,2180231114,1053059257,741614648,1598071746,1925389590,203809468,2336832552,1100287487,1895934009,3736275976,2632234200,2428589668,1636092795,1890988757,1952214088,1113045200],t.t)
B.e0=s([12,8,140,8,76,8,204,8,44,8,172,8,108,8,236,8,28,8,156,8,92,8,220,8,60,8,188,8,124,8,252,8,2,8,130,8,66,8,194,8,34,8,162,8,98,8,226,8,18,8,146,8,82,8,210,8,50,8,178,8,114,8,242,8,10,8,138,8,74,8,202,8,42,8,170,8,106,8,234,8,26,8,154,8,90,8,218,8,58,8,186,8,122,8,250,8,6,8,134,8,70,8,198,8,38,8,166,8,102,8,230,8,22,8,150,8,86,8,214,8,54,8,182,8,118,8,246,8,14,8,142,8,78,8,206,8,46,8,174,8,110,8,238,8,30,8,158,8,94,8,222,8,62,8,190,8,126,8,254,8,1,8,129,8,65,8,193,8,33,8,161,8,97,8,225,8,17,8,145,8,81,8,209,8,49,8,177,8,113,8,241,8,9,8,137,8,73,8,201,8,41,8,169,8,105,8,233,8,25,8,153,8,89,8,217,8,57,8,185,8,121,8,249,8,5,8,133,8,69,8,197,8,37,8,165,8,101,8,229,8,21,8,149,8,85,8,213,8,53,8,181,8,117,8,245,8,13,8,141,8,77,8,205,8,45,8,173,8,109,8,237,8,29,8,157,8,93,8,221,8,61,8,189,8,125,8,253,8,19,9,275,9,147,9,403,9,83,9,339,9,211,9,467,9,51,9,307,9,179,9,435,9,115,9,371,9,243,9,499,9,11,9,267,9,139,9,395,9,75,9,331,9,203,9,459,9,43,9,299,9,171,9,427,9,107,9,363,9,235,9,491,9,27,9,283,9,155,9,411,9,91,9,347,9,219,9,475,9,59,9,315,9,187,9,443,9,123,9,379,9,251,9,507,9,7,9,263,9,135,9,391,9,71,9,327,9,199,9,455,9,39,9,295,9,167,9,423,9,103,9,359,9,231,9,487,9,23,9,279,9,151,9,407,9,87,9,343,9,215,9,471,9,55,9,311,9,183,9,439,9,119,9,375,9,247,9,503,9,15,9,271,9,143,9,399,9,79,9,335,9,207,9,463,9,47,9,303,9,175,9,431,9,111,9,367,9,239,9,495,9,31,9,287,9,159,9,415,9,95,9,351,9,223,9,479,9,63,9,319,9,191,9,447,9,127,9,383,9,255,9,511,9,0,7,64,7,32,7,96,7,16,7,80,7,48,7,112,7,8,7,72,7,40,7,104,7,24,7,88,7,56,7,120,7,4,7,68,7,36,7,100,7,20,7,84,7,52,7,116,7,3,8,131,8,67,8,195,8,35,8,163,8,99,8,227,8],t.t)
B.e1=s([0,5,16,5,8,5,24,5,4,5,20,5,12,5,28,5,2,5,18,5,10,5,26,5,6,5,22,5,14,5,30,5,1,5,17,5,9,5,25,5,5,5,21,5,13,5,29,5,3,5,19,5,11,5,27,5,7,5,23,5],t.t)
B.as=s([0,1,2,2,3,4],t.t)
B.e3=s([0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,32,33,33,34,34,35,35,36,36,36,36,37,37,37,37,38,38,38,38,38,38,38,38,39,39,39,39,39,39,39,39,40,40,40,40,40,40,40,40,40,40,40,40,40,40,40,40,41,41,41,41,41,41,41,41,41,41,41,41,41,41,41,41,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42,42],t.t)
B.at=s([0,1,2,3,3,4,5,5,5],t.t)
B.e7=s([3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,37,39,41,43,47,51,59,67,83,99,131,259,515,1027,2051,4099,8195,16387,32771,65539],t.t)
B.m=s([99,124,119,123,242,107,111,197,48,1,103,43,254,215,171,118,202,130,201,125,250,89,71,240,173,212,162,175,156,164,114,192,183,253,147,38,54,63,247,204,52,165,229,241,113,216,49,21,4,199,35,195,24,150,5,154,7,18,128,226,235,39,178,117,9,131,44,26,27,110,90,160,82,59,214,179,41,227,47,132,83,209,0,237,32,252,177,91,106,203,190,57,74,76,88,207,208,239,170,251,67,77,51,133,69,249,2,127,80,60,159,168,81,163,64,143,146,157,56,245,188,182,218,33,16,255,243,210,205,12,19,236,95,151,68,23,196,167,126,61,100,93,25,115,96,129,79,220,34,42,144,136,70,238,184,20,222,94,11,219,224,50,58,10,73,6,36,92,194,211,172,98,145,149,228,121,231,200,55,109,141,213,78,169,108,86,244,234,101,122,174,8,186,120,37,46,28,166,180,198,232,221,116,31,75,189,139,138,112,62,181,102,72,3,246,14,97,53,87,185,134,193,29,158,225,248,152,17,105,217,142,148,155,30,135,233,206,85,40,223,140,161,137,13,191,230,66,104,65,153,45,15,176,84,187,22],t.t)
B.e8=s([0,0,0,1,2,2,0,2,3],t.t)
B.ed=s([0,2048,1792,1642,1536,1453,1386,1329,1280,1236,1197,1162,1130,1100,1073,1047,1024,1001,980,960,941,923,906,889,874,859,844,830,817,804,791,779,768,756,745,734,724,714,704,694,685,676,667,658,650,642,633,626,618,610,603,595,588,581,574,567,561,554,548,542,535,529,523,517,512,506,500,495,489,484,478,473,468,463,458,453,448,443,438,434,429,424,420,415,411,407,402,398,394,390,386,382,377,373,370,366,362,358,354,350,347,343,339,336,332,329,325,322,318,315,311,308,305,302,298,295,292,289,286,282,279,276,273,270,267,264,261,258,256,253,250,247,244,241,239,236,233,230,228,225,222,220,217,215,212,209,207,204,202,199,197,194,192,190,187,185,182,180,178,175,173,171,168,166,164,162,159,157,155,153,151,149,146,144,142,140,138,136,134,132,130,128,126,123,121,119,117,115,114,112,110,108,106,104,102,100,98,96,94,93,91,89,87,85,83,82,80,78,76,74,73,71,69,67,66,64,62,61,59,57,55,54,52,50,49,47,46,44,42,41,39,37,36,34,33,31,30,28,26,25,23,22,20,19,17,16,14,13,11,10,8,7,5,4,2,1],t.t)
B.av=s([0,0,0,0,0,3137339392,3214606336,3215287040,3081069667],t.t)
B.h=s([2774754246,2222750968,2574743534,2373680118,234025727,3177933782,2976870366,1422247313,1345335392,50397442,2842126286,2099981142,436141799,1658312629,3870010189,2591454956,1170918031,2642575903,1086966153,2273148410,368769775,3948501426,3376891790,200339707,3970805057,1742001331,4255294047,3937382213,3214711843,4154762323,2524082916,1539358875,3266819957,486407649,2928907069,1780885068,1513502316,1094664062,49805301,1338821763,1546925160,4104496465,887481809,150073849,2473685474,1943591083,1395732834,1058346282,201589768,1388824469,1696801606,1589887901,672667696,2711000631,251987210,3046808111,151455502,907153956,2608889883,1038279391,652995533,1764173646,3451040383,2675275242,453576978,2659418909,1949051992,773462580,756751158,2993581788,3998898868,4221608027,4132590244,1295727478,1641469623,3467883389,2066295122,1055122397,1898917726,2542044179,4115878822,1758581177,0,753790401,1612718144,536673507,3367088505,3982187446,3194645204,1187761037,3653156455,1262041458,3729410708,3561770136,3898103984,1255133061,1808847035,720367557,3853167183,385612781,3309519750,3612167578,1429418854,2491778321,3477423498,284817897,100794884,2172616702,4031795360,1144798328,3131023141,3819481163,4082192802,4272137053,3225436288,2324664069,2912064063,3164445985,1211644016,83228145,3753688163,3249976951,1977277103,1663115586,806359072,452984805,250868733,1842533055,1288555905,336333848,890442534,804056259,3781124030,2727843637,3427026056,957814574,1472513171,4071073621,2189328124,1195195770,2892260552,3881655738,723065138,2507371494,2690670784,2558624025,3511635870,2145180835,1713513028,2116692564,2878378043,2206763019,3393603212,703524551,3552098411,1007948840,2044649127,3797835452,487262998,1994120109,1004593371,1446130276,1312438900,503974420,3679013266,168166924,1814307912,3831258296,1573044895,1859376061,4021070915,2791465668,2828112185,2761266481,937747667,2339994098,854058965,1137232011,1496790894,3077402074,2358086913,1691735473,3528347292,3769215305,3027004632,4199962284,133494003,636152527,2942657994,2390391540,3920539207,403179536,3585784431,2289596656,1864705354,1915629148,605822008,4054230615,3350508659,1371981463,602466507,2094914977,2624877800,555687742,3712699286,3703422305,2257292045,2240449039,2423288032,1111375484,3300242801,2858837708,3628615824,84083462,32962295,302911004,2741068226,1597322602,4183250862,3501832553,2441512471,1489093017,656219450,3114180135,954327513,335083755,3013122091,856756514,3144247762,1893325225,2307821063,2811532339,3063651117,572399164,2458355477,552200649,1238290055,4283782570,2015897680,2061492133,2408352771,4171342169,2156497161,386731290,3669999461,837215959,3326231172,3093850320,3275833730,2962856233,1999449434,286199582,3417354363,4233385128,3602627437,974525996],t.t)
B.O=s([4122539820,1601664860,2224250662,1803207698,3058150825,3396537548,2959457099,290435550,878202494,2352652240,1318576508,1793223429,973330243,3164186116,3469542436,583271503,1994290885,2233738654,2625972470,1538124490,2253797126,3792270633,688015199,2742409353,2947754647,967175142,3458667738,948168249,35565442,388163230,228194,2250290728,77237573,1569245941,2237060881,3868557632,83340916,4234173471,2191461428,1757231648,1342032005,3324319646,2222185988,2319298331,1358989346,2958444210,1775721746,3000093791,2359118361,361845948,3284930804,2881306627,3496860700,3971576721,3192448743,3984601134,880925489,3470800199,2898523772,3668038160,1707833117,2357171916,2394059127,89596893,3347682573,1154323646,2471488220,922792235,1581801233,3988648322,506341958,4251219578,694798961,3626957436,2638670227,1589361198,3763779198,98992683,2497134421,1939669920,3446673597,3063634435,1163852284,3617293044,2258416970,2269757793,953263354,1636160037,3027572335,2495343035,2752787784,1913215473,2062370688,3127584442,3503171140,970990354,2218159476,1618531592,2832111420,1928140734,566436770,2588084993,2573391383,3819929838,2869750045,2626484059,1393463014,3516550588,787909644,4114570610,3225053206,1084773638,1231965855,2620459367,2019034226,3046839456,657990850,993559927,1723830842,3562845523,1202592346,613595782,904070230,2653066841,1197807658,1183255407,1824175653,3909719058,3719076398,1501897409,1903298670,1717970162,3746563018,1346074679,2294333915,2018917641,1490360421,2902206621,393638318,3327272177,4219066530,1105815511,736223489,3403261082,1713727535,1848186987,966087493,2059431504,56491956,3258628980,1117631065,525642462,3307733672,58527753,1791698744,520824307,4099810641,3998188091,2332992217,2508243703,1005408668,3165970913,267670146,1035665674,2638409057,1329451623,1536365504,1649919355,2702489600,2338198594,3254661404,297876811,1726510654,2739688808,2342005489,3261263965,4001920762,2859858871,2321720528,3513957162,3242038435,3074726551,1841019549,3244098428,3347451935,496165105,3615916457,127973275,4128943913,1657383865,754783996,3553327833,2257345383,1147292961,635850889,2624904663,3120835316,2814604387,1320265017,1180319434,3188317168,990238154,2001623606,726954682,1201742354,701596621,1347095713,2398462687,3757825981,3796201145,1187851055,3202565684,4071553278,2174589123,897536630,3562642785,614811704,2042909667,142616200,2442310841,685413991,394451948,1324579904,1485740714,2285353222,1371316147,3244619585,3555780054,3155384842,1883992250,110942312,4150405850,3157768841,3770269867,1203849729,842355446,1325431115,2901317819,1896341117,1668966869,2293201211,3069322590,4089857643,2274997656,3263743510,2860464985,2177524687,1123853309,2295880398,916612939,218459091,2032372199,3848026476,1318966061,3204141125,1910948006,2527801873,1586620620,3213544216,3733928145,1725621640,23537158,2201706519,2267224059,3095140082,3519621220,3681970804,3851118236,2305138565,3323205566,3369774469,1611786764,1990505829,3070131886,2758398085,4129518354,2867869270,2208557420,1304130671,2217015224,104363354,4108627137,1031276533,3185984646,398355855,1539012153,151253197,1155282396,1740010218,4260436332,2792816531,3981214449,1377636356,3305455005,934976208,2630652418,2229620009,2058156881,168512375,1779708997,136369265,3792385166,410269756,3091023580,2548952775,2716852508,3006326027,467419818,500767061,3463503922,2769604024,2401843669,663823167,3641555411,2070350412,3306125979,2009103658,96919461,3816262502,1188079354,3013381850,1203070793,2470368328,2916871976,2944690934,2877098996,240841224,3949358665,1583751927,892652906,696102602,1122982766,2251140851,3545577894,3867615817,2408455849,2551993097,1036047730,4194939071,3213294581,816965985,1713479445,1894241382,3183803267,1516663662,905095401,3453704658,3082926831,3603419719,3530394006,3930995178,3369999267,1402768305,2678304754,167317068,1607796952,2739820886,4222563205,774868501,490664821,389452265,3091181249,3092942166,3204539257,2206349330,1732283107,3104804891,3183479149,2087375657,868019301,1991990831,747296149,957318426,1827958056,3286632013,2713901682,3307867152,486167433,3616452484,2751186224,931248610,680237438,1942157022,2822571460,69373494,1281056471,2642034399,228866321,2396847834,610821974,1584818087,3081352097,1280260255,2705553693,2961948930,1034407388,2058665530,3844714956,1968070962,3689369593,1902335042,2822364997,795849060,1069437662,2518551106,3480912247,4088683907,3634295530,3997033679,1248738971,3446163540,741512679,3838763366,1282958895,2571588747,1196189892,634861431,2783808267,13178289,3593910268,566409845,3652244186,1600871887,1619682465,3706925861,1610176268,1664848420,416208110,3241598432,2953098058,1489798064,1565208410,1588864221,2727232210,1658799926,2537147800,3034625060,2246364695,383905985,4188590567,2395181415,123080383,1656385069,4073495987,3422156031,2010659350,2027542480,2100018372,4015344865,3760996852,2373288210,2127362381,2847224630,3409742341,952380427,4099690385,1678283725,4098394211,2162963644,1465820520,972236021,3029248576,3923373343,2399097471,2451897349,2361762324,3132752048,1291745089,815439634,265245359,2774070252,1700946450,1112272011,2061155887,1096951059,2796463155,3096290005,843884440,3532092219,609560740,2588174718,1835577027,2064683966,793361192,1354493027,775785133,1826162467,3790242435,2306580084,833629171,564067787,864710727,990056944,2726037078,3675766673,3235616487,2362768747,1317381554,4205867269,1269186717,1087831683,531226585,2939522539,2910681374,3951889957,2791194200,3150697439,350258560,217534962,2127407915,726507855,638834932],t.t)
B.ef=s([0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,1,2,2,3,3,4,6,7,8,9,10,11,12,13,14,15,16],t.t)
B.X=s([],t.t)
B.eg=s([5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5],t.t)
B.aw=s([3614090360,3905402710,606105819,3250441966,4118548399,1200080426,2821735955,4249261313,1770035416,2336552879,4294925233,2304563134,1804603682,4254626195,2792965006,1236535329,4129170786,3225465664,643717713,3921069994,3593408605,38016083,3634488961,3889429448,568446438,3275163606,4107603335,1163531501,2850285829,4243563512,1735328473,2368359562,4294588738,2272392833,1839030562,4259657740,2763975236,1272893353,4139469664,3200236656,681279174,3936430074,3572445317,76029189,3654602809,3873151461,530742520,3299628645,4096336452,1126891415,2878612391,4237533241,1700485571,2399980690,4293915773,2240044497,1873313359,4264355552,2734768916,1309151649,4149444226,3174756917,718787259,3951481745],t.t)
B.p=s([0,1996959894,3993919788,2567524794,124634137,1886057615,3915621685,2657392035,249268274,2044508324,3772115230,2547177864,162941995,2125561021,3887607047,2428444049,498536548,1789927666,4089016648,2227061214,450548861,1843258603,4107580753,2211677639,325883990,1684777152,4251122042,2321926636,335633487,1661365465,4195302755,2366115317,997073096,1281953886,3579855332,2724688242,1006888145,1258607687,3524101629,2768942443,901097722,1119000684,3686517206,2898065728,853044451,1172266101,3705015759,2882616665,651767980,1373503546,3369554304,3218104598,565507253,1454621731,3485111705,3099436303,671266974,1594198024,3322730930,2970347812,795835527,1483230225,3244367275,3060149565,1994146192,31158534,2563907772,4023717930,1907459465,112637215,2680153253,3904427059,2013776290,251722036,2517215374,3775830040,2137656763,141376813,2439277719,3865271297,1802195444,476864866,2238001368,4066508878,1812370925,453092731,2181625025,4111451223,1706088902,314042704,2344532202,4240017532,1658658271,366619977,2362670323,4224994405,1303535960,984961486,2747007092,3569037538,1256170817,1037604311,2765210733,3554079995,1131014506,879679996,2909243462,3663771856,1141124467,855842277,2852801631,3708648649,1342533948,654459306,3188396048,3373015174,1466479909,544179635,3110523913,3462522015,1591671054,702138776,2966460450,3352799412,1504918807,783551873,3082640443,3233442989,3988292384,2596254646,62317068,1957810842,3939845945,2647816111,81470997,1943803523,3814918930,2489596804,225274430,2053790376,3826175755,2466906013,167816743,2097651377,4027552580,2265490386,503444072,1762050814,4150417245,2154129355,426522225,1852507879,4275313526,2312317920,282753626,1742555852,4189708143,2394877945,397917763,1622183637,3604390888,2714866558,953729732,1340076626,3518719985,2797360999,1068828381,1219638859,3624741850,2936675148,906185462,1090812512,3747672003,2825379669,829329135,1181335161,3412177804,3160834842,628085408,1382605366,3423369109,3138078467,570562233,1426400815,3317316542,2998733608,733239954,1555261956,3268935591,3050360625,752459403,1541320221,2607071920,3965973030,1969922972,40735498,2617837225,3943577151,1913087877,83908371,2512341634,3803740692,2075208622,213261112,2463272603,3855990285,2094854071,198958881,2262029012,4057260610,1759359992,534414190,2176718541,4139329115,1873836001,414664567,2282248934,4279200368,1711684554,285281116,2405801727,4167216745,1634467795,376229701,2685067896,3608007406,1308918612,956543938,2808555105,3495958263,1231636301,1047427035,2932959818,3654703836,1088359270,936918e3,2847714899,3736837829,1202900863,817233897,3183342108,3401237130,1404277552,615818150,3134207493,3453421203,1423857449,601450431,3009837614,3294710456,1567103746,711928724,3020668471,3272380065,1510334235,755167117],t.t)
B.dd=s([19,12,13,1,6,1,0,19,13,14,1,7,0,0,20,15,16,1,6,0,0,21,16,17,1,5,0,1,21,18,18,1,5,0,1,21,18,19,3,5,64,2,21,18,19,3,5,64,3,21,19,20,4,5,96,3,21,19,20,4,5,128,4,22,20,21,4,5,128,4,22,21,22,5,5,192,4,22,21,22,6,5,256,4,22,22,23,6,5,512,4,22,22,22,4,5,32,5,22,22,23,5,5,32,5,22,23,23,6,5,32,5,22,22,22,5,5,48,6,23,23,22,5,4,64,6,23,23,22,6,3,64,7,23,24,22,7,3,256,8,25,25,23,7,3,256,8,26,26,24,7,3,512,8,27,27,25,9,3,999,8],t.t)
B.ea=s([18,12,13,1,5,1,0,18,13,14,1,6,0,0,18,14,14,1,5,0,1,18,16,16,1,4,0,1,18,16,17,3,5,64,2,18,17,18,5,5,64,2,18,18,19,3,5,64,3,18,18,19,4,4,96,3,18,18,19,4,4,128,4,18,18,19,5,4,128,4,18,18,19,6,4,192,4,18,18,19,5,4,12,5,18,19,19,7,4,12,5,18,18,19,4,4,16,6,18,18,19,4,3,32,6,18,18,19,6,3,128,6,18,19,19,6,3,128,7,18,19,19,8,3,256,7,18,19,19,6,3,128,8,18,19,19,8,3,256,8,18,19,19,10,3,512,8,18,19,19,12,3,512,8,18,19,19,13,3,999,8],t.t)
B.ee=s([17,12,12,1,5,1,0,17,12,13,1,6,0,0,17,13,15,1,5,0,0,17,15,16,2,5,0,1,17,17,17,2,4,0,1,17,16,17,3,4,64,2,17,16,17,3,4,64,3,17,16,17,3,4,96,4,17,16,17,4,4,128,4,17,16,17,5,4,128,4,17,16,17,6,4,192,4,17,17,17,5,4,8,5,17,18,17,7,4,12,5,17,18,17,3,4,12,6,17,18,17,4,3,32,6,17,18,17,6,3,256,6,17,18,17,6,3,128,7,17,18,17,8,3,256,7,17,18,17,10,3,512,7,17,18,17,5,3,256,8,17,18,17,7,3,512,8,17,18,17,9,3,512,8,17,18,17,11,3,999,8],t.t)
B.es=s([14,12,13,1,5,1,0,14,14,15,1,5,0,0,14,14,15,1,4,0,0,14,14,15,2,4,0,1,14,14,14,4,4,64,2,14,14,14,3,4,64,3,14,14,14,4,4,64,4,14,14,14,6,4,96,4,14,14,14,8,4,128,4,14,15,14,5,4,8,5,14,15,14,9,4,8,5,14,15,14,3,4,12,6,14,15,14,4,3,24,6,14,15,14,5,3,32,7,14,15,15,6,3,64,7,14,15,15,7,3,256,7,14,15,15,5,3,48,8,14,15,15,6,3,128,8,14,15,15,7,3,256,8,14,15,15,8,3,256,8,14,15,15,8,3,512,8,14,15,15,9,3,512,8,14,15,15,10,3,999,8],t.t)
B.ej=s([B.dd,B.ea,B.ee,B.es],t.q)
B.ax=s([16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15],t.t)
B.ek=s([4,3,2,2,2,2,2,2,2,2,2,2,2,1,1,1,2,2,2,2,2,2,2,2,2,3,2,1,1,1,1,1,-1,-1,-1,-1],t.t)
B.em=s([1,4,3,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,-1,-1,-1,-1,-1,-1,-1],t.t)
B.ay=s([3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258],t.t)
B.en=s([1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577],t.t)
B.e5=s([4206,u.i,13],t.f)
B.ep=s([B.e5],t.Q)
B.er=s([6,2,1,1,2,3,4,4,4,3,2],t.t)
B.et=s([8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,9,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,8,8,8,8,8,8,8,8],t.t)
B.az=s([0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0,0,0],t.t)
B.ey={"onCreate()V":0,"onTerminate()V":1,"onConfigurationChanged(Landroid/content/res/Configuration;)V":2,"onLowMemory()V":3,"onTrimMemory(I)V":4}
B.eu=new A.bz(B.ey,[1,1,2,1,2],A.cg("bz<m,f>"))
B.eA={c18cefb9815c3a3052c9954aded96f3eb5130cad497e69df8560ef189e4cf987:0,f44038d7d5377762be653d86ef8ac42265f40c94b2f4f264286c60329102a511:1,c28b0da939034ca1bf44eeeaa3b495736e271e9cb4aed354b52af7b88b733905:2,bebe619fbaa6b75638578abe7fd10d0acc26b2cfef180fb30a47dec8fc435cd2:3}
B.ev=new A.bz(B.eA,["4.3.0","4.3.0","4.3.2","4.3.2"],A.cg("bz<m,m>"))
B.aA={}
B.ew=new A.bz(B.aA,[],A.cg("bz<m,ap>"))
B.eB=new A.a2(1,0)
B.eI=new A.bQ(0,0)
B.eJ=new A.bQ(1,1)
B.aC=new A.bQ(3,0)
B.ez={QuotaExceededError:0,NS_ERROR_DOM_QUOTA_REACHED:1,NotAllowedError:2,SecurityError:3,NotFoundError:4,NotReadableError:5,InvalidStateError:6,NoModificationAllowedError:7,UnknownError:8,AbortError:9,NotSupportedError:10,DataError:11,OperationError:12}
B.eK=new A.cn(B.ez,13,t.U)
B.aD=new A.cn(B.aA,0,t.U)
B.ex={QuotaExceededError:0,NS_ERROR_DOM_QUOTA_REACHED:1,NotAllowedError:2,SecurityError:3,NotFoundError:4,NotReadableError:5,InvalidStateError:6,NoModificationAllowedError:7,UnknownError:8}
B.eL=new A.cn(B.ex,9,t.U)
B.eM=A.b9("vu")
B.eN=A.b9("lI")
B.eO=A.b9("q6")
B.eP=A.b9("q7")
B.eQ=A.b9("fo")
B.eR=A.b9("lM")
B.eS=A.b9("q8")
B.eT=A.b9("a1")
B.eU=A.b9("F")
B.eV=A.b9("m_")
B.eW=A.b9("iH")
B.eX=A.b9("qB")
B.eY=A.b9("ap")
B.eZ=new A.fW(!1)
B.P=new A.db(0,"none")
B.f_=new A.db(1,"partial")
B.f0=new A.db(2,"full")
B.I=new A.db(3,"finish")})();(function staticFields(){$.k9=null
$.aZ=A.i([],t.f)
$.nw=null
$.iz=0
$.lY=A.ts()
$.nf=null
$.ne=null
$.oO=null
$.oI=null
$.oU=null
$.ld=null
$.lo=null
$.mA=null
$.kg=A.i([],A.cg("H<n<F>?>"))
$.dj=null
$.eI=null
$.eJ=null
$.mq=!1
$.Z=B.u
$.nU=null
$.nV=null
$.nW=null
$.nX=null
$.m6=A.jH("_lastQuoRemDigits")
$.m7=A.jH("_lastQuoRemUsed")
$.ek=A.jH("_lastRemUsed")
$.m8=A.jH("_lastRem_nsh")
$.bl=A.md()
$.oE=null
$.mk=null
$.aF=A.i([1116352408,1899447441,3049323471,3921009573,961987163,1508970993,2453635748,2870763221,3624381080,310598401,607225278,1426881987,1925078388,2162078206,2614888103,3248222580,3835390401,4022224774,264347078,604807628,770255983,1249150122,1555081692,1996064986,2554220882,2821834349,2952996808,3210313671,3336571891,3584528711,113926993,338241895,666307205,773529912,1294757372,1396182291,1695183700,1986661051,2177026350,2456956037,2730485921,2820302411,3259730800,3345764771,3516065817,3600352804,4094571909,275423344,430227734,506948616,659060556,883997877,958139571,1322822218,1537002063,1747873779,1955562222,2024104815,2227730452,2361852424,2428436474,2756734187,3204031479,3329325298],t.t)
$.lW=!1
$.ag=A.i([4294967295,2147483647,1073741823,536870911,268435455,134217727,67108863,33554431,16777215,8388607,4194303,2097151,1048575,524287,262143,131071,65535,32767,16383,8191,4095,2047,1023,511,255,127,63,31,15,7,3,1,0],t.t)
$.ht=!1
$.ku=null
$.hu=!1
$.eG=null})();(function lazyInitializers(){var s=hunkHelpers.lazyFinal,r=hunkHelpers.lazy
s($,"vw","p4",()=>A.lf("_$dart_dartClosure"))
s($,"vv","mL",()=>A.lf("_$dart_dartClosure_dartJSInterop"))
s($,"w0","pl",()=>A.ir(0))
s($,"wl","px",()=>A.i([new J.fr()],A.cg("H<ec>")))
s($,"vG","p8",()=>A.bO(A.iG({
toString:function(){return"$receiver$"}})))
s($,"vH","p9",()=>A.bO(A.iG({$method$:null,
toString:function(){return"$receiver$"}})))
s($,"vI","pa",()=>A.bO(A.iG(null)))
s($,"vJ","pb",()=>A.bO(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(q){return q.message}}()))
s($,"vM","pe",()=>A.bO(A.iG(void 0)))
s($,"vN","pf",()=>A.bO(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(q){return q.message}}()))
s($,"vL","pd",()=>A.bO(A.nH(null)))
s($,"vK","pc",()=>A.bO(function(){try{null.$method$}catch(q){return q.message}}()))
s($,"vP","ph",()=>A.bO(A.nH(void 0)))
s($,"vO","pg",()=>A.bO(function(){try{(void 0).$method$}catch(q){return q.message}}()))
s($,"vR","mO",()=>A.qT())
s($,"wg","pu",()=>A.ir(4096))
s($,"we","ps",()=>new A.ko().$0())
s($,"wf","pt",()=>new A.kn().$0())
s($,"vT","mP",()=>A.qm(A.T(A.i([-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-1,-2,-2,-2,-2,-2,62,-2,62,-2,63,52,53,54,55,56,57,58,59,60,61,-2,-2,-2,-1,-2,-2,-2,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,-2,-2,-2,-2,63,-2,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,-2,-2,-2,-2,-2],t.t))))
s($,"vS","pi",()=>A.ir(0))
s($,"wi","pw",()=>A.qn(0))
s($,"w_","af",()=>A.c9(0))
s($,"vY","al",()=>A.c9(1))
s($,"vZ","mS",()=>A.c9(2))
s($,"vW","mR",()=>$.al().ai(0))
s($,"vU","mQ",()=>A.c9(1e4))
r($,"vX","pk",()=>A.aJ("^\\s*([+-]?)((0x[a-f0-9]+)|(\\d+)|([a-z0-9]+))\\s*$",!1))
s($,"vV","pj",()=>A.ir(8))
s($,"wj","hD",()=>A.mD(B.eU))
s($,"vE","mN",()=>{A.qq()
return $.iz})
s($,"vC","lx",()=>{var q=new A.hb(A.qk(8))
q.hh()
return q})
s($,"vx","mM",()=>A.pZ(B.D.gR(A.e3(A.i([1],t.t))),0,null).getInt8(0)===1?B.i:B.A)
s($,"w7","mV",()=>A.bm(B.dq))
s($,"w6","ly",()=>A.bm(B.W))
s($,"w5","po",()=>A.bm(B.dw))
s($,"w4","mU",()=>A.bm(B.ax))
s($,"w1","mT",()=>A.bm(B.dS))
s($,"w8","mW",()=>A.bm(B.dW))
s($,"w3","pn",()=>A.e3(B.du))
s($,"w2","pm",()=>A.e3(B.dP))
s($,"wd","lz",()=>A.e3(B.e0))
s($,"wb","mX",()=>A.e3(B.e1))
s($,"wc","pr",()=>A.mh($.lz(),$.mV(),257,286,15))
s($,"wa","pq",()=>A.mh($.mX(),$.ly(),0,30,15))
s($,"w9","pp",()=>A.mh(null,$.po(),0,19,7))
s($,"vz","p6",()=>A.lL(B.et,!1))
s($,"vy","p5",()=>A.lL(B.eg,!1))
s($,"wp","n_",()=>A.iq(B.dp))
s($,"wq","pz",()=>A.iq(B.dT))
s($,"ws","hE",()=>A.bm(B.ef))
s($,"wt","pA",()=>A.iq(B.e7))
s($,"wv","eO",()=>A.bm(B.dG))
s($,"ww","pB",()=>{var q,p=A.i([],t.t)
for(q=0;q<=31;++q)p.push(B.a.B(1,q))
return A.iq(p)})
s($,"wx","pC",()=>{var q,p=A.i([],t.t)
for(q=0;q<=31;++q)p.push(q)
return A.bm(p)})
s($,"wB","n2",()=>A.i([$.pz(),$.pB(),$.pA()],A.cg("H<iH>")))
s($,"wC","n3",()=>A.i([$.hE(),$.pC(),$.eO()],t.a))
s($,"wo","mZ",()=>A.rM())
s($,"wy","lA",()=>A.lU(B.ek))
s($,"wz","lB",()=>A.lU(B.em))
s($,"wA","lC",()=>A.lU(B.dY))
s($,"wr","n0",()=>A.bm(B.dr))
s($,"wu","n1",()=>A.bm(B.e3))
s($,"wk","mY",()=>A.e3(B.ed))
s($,"vQ","hC",()=>A.rn(0,0))
s($,"vB","p7",()=>{var q=new A.ix()
q.hc()
return q})
r($,"wh","pv",()=>A.d8(255))
s($,"wn","py",()=>A.d8(128))})();(function nativeSupport(){!function(){var s=function(a){var m={}
m[a]=1
return Object.keys(hunkHelpers.convertToFastObject(m))[0]}
v.getIsolateTag=function(a){return s("___dart_"+a+v.isolateTag)}
var r="___dart_isolate_tags_"
var q=Object[r]||(Object[r]=Object.create(null))
var p="_ZxYxX"
for(var o=0;;o++){var n=s(p+"_"+o+"_")
if(!(n in q)){q[n]=1
v.isolateTag=n
break}}v.dispatchPropertyName=v.getIsolateTag("dispatch_record")}()
hunkHelpers.setOrUpdateInterceptorsByTag({SharedArrayBuffer:A.c1,ArrayBuffer:A.d1,ArrayBufferView:A.e1,DataView:A.e0,Float32Array:A.fB,Float64Array:A.fC,Int16Array:A.fD,Int32Array:A.fE,Int8Array:A.fF,Uint16Array:A.e2,Uint32Array:A.e4,Uint8ClampedArray:A.e5,CanvasPixelArray:A.e5,Uint8Array:A.aV})
hunkHelpers.setOrUpdateLeafTags({SharedArrayBuffer:true,ArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.ao.$nativeSuperclassTag="ArrayBufferView"
A.er.$nativeSuperclassTag="ArrayBufferView"
A.es.$nativeSuperclassTag="ArrayBufferView"
A.c2.$nativeSuperclassTag="ArrayBufferView"
A.et.$nativeSuperclassTag="ArrayBufferView"
A.eu.$nativeSuperclassTag="ArrayBufferView"
A.aU.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$0=function(){return this()}
Function.prototype.$3=function(a,b,c){return this(a,b,c)}
Function.prototype.$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$5=function(a,b,c,d,e){return this(a,b,c,d,e)}
Function.prototype.$6=function(a,b,c,d,e,f){return this(a,b,c,d,e,f)}
Function.prototype.$1$2=function(a,b){return this(a,b)}
Function.prototype.$1$1=function(a){return this(a)}
Function.prototype.$7=function(a,b,c,d,e,f,g){return this(a,b,c,d,e,f,g)}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var s=document.scripts
function onLoad(b){for(var q=0;q<s.length;++q){s[q].removeEventListener("load",onLoad,false)}a(b.target)}for(var r=0;r<s.length;++r){s[r].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var s=A.v8
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()