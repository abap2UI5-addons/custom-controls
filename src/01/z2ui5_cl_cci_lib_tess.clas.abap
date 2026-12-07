* =====================================================================
* GENERATED FILE - DO NOT EDIT
* lib/tesseract.js - tesseract.js@7.0.0 tools/tesseract-entry.mjs
* Licence: Apache-2.0 - the text is in LICENSES-THIRD-PARTY.txt of
* abap2UI5-addons/custom-controls.
* An esbuild bundle of that file and what it imports, as a terser print.
* Served as z2ui5-name=lib/tesseract.js, hash ab246dc228f684e2.
*
* The copyright notices and licence texts of what this file carries:
*
* ============================================================================
* tesseract.js 7.0.0  -  Apache-2.0
* https://github.com/naptha/tesseract.js
* ============================================================================
*
*                                  Apache License
*                            Version 2.0, January 2004
*                         http://www.apache.org/licenses/
*
*    TERMS AND CONDITIONS FOR USE, REPRODUCTION, AND DISTRIBUTION
*
*    1. Definitions.
*
*       "License" shall mean the terms and conditions for use, reproduction,
*       and distribution as defined by Sections 1 through 9 of this document.
*
*       "Licensor" shall mean the copyright owner or entity authorized by
*       the copyright owner that is granting the License.
*
*       "Legal Entity" shall mean the union of the acting entity and all
*       other entities that control, are controlled by, or are under common
*       control with that entity. For the purposes of this definition,
*       "control" means (i) the power, direct or indirect, to cause the
*       direction or management of such entity, whether by contract or
*       otherwise, or (ii) ownership of fifty percent (50%) or more of the
*       outstanding shares, or (iii) beneficial ownership of such entity.
*
*       "You" (or "Your") shall mean an individual or Legal Entity
*       exercising permissions granted by this License.
*
*       "Source" form shall mean the preferred form for making modifications,
*       including but not limited to software source code, documentation
*       source, and configuration files.
*
*       "Object" form shall mean any form resulting from mechanical
*       transformation or translation of a Source form, including but
*       not limited to compiled object code, generated documentation,
*       and conversions to other media types.
*
*       "Work" shall mean the work of authorship, whether in Source or
*       Object form, made available under the License, as indicated by a
*       copyright notice that is included in or attached to the work
*       (an example is provided in the Appendix below).
*
*       "Derivative Works" shall mean any work, whether in Source or Object
*       form, that is based on (or derived from) the Work and for which the
*       editorial revisions, annotations, elaborations, or other modifications
*       represent, as a whole, an original work of authorship. For the purposes
*       of this License, Derivative Works shall not include works that remain
*       separable from, or merely link (or bind by name) to the interfaces of,
*       the Work and Derivative Works thereof.
*
*       "Contribution" shall mean any work of authorship, including
*       the original version of the Work and any modifications or additions
*       to that Work or Derivative Works thereof, that is intentionally
*       submitted to Licensor for inclusion in the Work by the copyright owner
*       or by an individual or Legal Entity authorized to submit on behalf of
*       the copyright owner. For the purposes of this definition, "submitted"
*       means any form of electronic, verbal, or written communication sent
*       to the Licensor or its representatives, including but not limited to
*       communication on electronic mailing lists, source code control systems,
*       and issue tracking systems that are managed by, or on behalf of, the
*       Licensor for the purpose of discussing and improving the Work, but
*       excluding communication that is conspicuously marked or otherwise
*       designated in writing by the copyright owner as "Not a Contribution."
*
*       "Contributor" shall mean Licensor and any individual or Legal Entity
*       on behalf of whom a Contribution has been received by Licensor and
*       subsequently incorporated within the Work.
*
*    2. Grant of Copyright License. Subject to the terms and conditions of
*       this License, each Contributor hereby grants to You a perpetual,
*       worldwide, non-exclusive, no-charge, royalty-free, irrevocable
*       copyright license to reproduce, prepare Derivative Works of,
*       publicly display, publicly perform, sublicense, and distribute the
*       Work and such Derivative Works in Source or Object form.
*
*    3. Grant of Patent License. Subject to the terms and conditions of
*       this License, each Contributor hereby grants to You a perpetual,
*       worldwide, non-exclusive, no-charge, royalty-free, irrevocable
*       (except as stated in this section) patent license to make, have made,
*       use, offer to sell, sell, import, and otherwise transfer the Work,
*       where such license applies only to those patent claims licensable
*       by such Contributor that are necessarily infringed by their
*       Contribution(s) alone or by combination of their Contribution(s)
*       with the Work to which such Contribution(s) was submitted. If You
*       institute patent litigation against any entity (including a
*       cross-claim or counterclaim in a lawsuit) alleging that the Work
*       or a Contribution incorporated within the Work constitutes direct
*       or contributory patent infringement, then any patent licenses
*       granted to You under this License for that Work shall terminate
*       as of the date such litigation is filed.
*
*    4. Redistribution. You may reproduce and distribute copies of the
*       Work or Derivative Works thereof in any medium, with or without
*       modifications, and in Source or Object form, provided that You
*       meet the following conditions:
*
*       (a) You must give any other recipients of the Work or
*           Derivative Works a copy of this License; and
*
*       (b) You must cause any modified files to carry prominent notices
*           stating that You changed the files; and
*
*       (c) You must retain, in the Source form of any Derivative Works
*           that You distribute, all copyright, patent, trademark, and
*           attribution notices from the Source form of the Work,
*           excluding those notices that do not pertain to any part of
*           the Derivative Works; and
*
*       (d) If the Work includes a "NOTICE" text file as part of its
*           distribution, then any Derivative Works that You distribute must
*           include a readable copy of the attribution notices contained
*           within such NOTICE file, excluding those notices that do not
*           pertain to any part of the Derivative Works, in at least one
*           of the following places: within a NOTICE text file distributed
*           as part of the Derivative Works; within the Source form or
*           documentation, if provided along with the Derivative Works; or,
*           within a display generated by the Derivative Works, if and
*           wherever such third-party notices normally appear. The contents
*           of the NOTICE file are for informational purposes only and
*           do not modify the License. You may add Your own attribution
*           notices within Derivative Works that You distribute, alongside
*           or as an addendum to the NOTICE text from the Work, provided
*           that such additional attribution notices cannot be construed
*           as modifying the License.
*
*       You may add Your own copyright statement to Your modifications and
*       may provide additional or different license terms and conditions
*       for use, reproduction, or distribution of Your modifications, or
*       for any such Derivative Works as a whole, provided Your use,
*       reproduction, and distribution of the Work otherwise complies with
*       the conditions stated in this License.
*
*    5. Submission of Contributions. Unless You explicitly state otherwise,
*       any Contribution intentionally submitted for inclusion in the Work
*       by You to the Licensor shall be under the terms and conditions of
*       this License, without any additional terms or conditions.
*       Notwithstanding the above, nothing herein shall supersede or modify
*       the terms of any separate license agreement you may have executed
*       with Licensor regarding such Contributions.
*
*    6. Trademarks. This License does not grant permission to use the trade
*       names, trademarks, service marks, or product names of the Licensor,
*       except as required for reasonable and customary use in describing the
*       origin of the Work and reproducing the content of the NOTICE file.
*
*    7. Disclaimer of Warranty. Unless required by applicable law or
*       agreed to in writing, Licensor provides the Work (and each
*       Contributor provides its Contributions) on an "AS IS" BASIS,
*       WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or
*       implied, including, without limitation, any warranties or conditions
*       of TITLE, NON-INFRINGEMENT, MERCHANTABILITY, or FITNESS FOR A
*       PARTICULAR PURPOSE. You are solely responsible for determining the
*       appropriateness of using or redistributing the Work and assume any
*       risks associated with Your exercise of permissions under this License.
*
*    8. Limitation of Liability. In no event and under no legal theory,
*       whether in tort (including negligence), contract, or otherwise,
*       unless required by applicable law (such as deliberate and grossly
*       negligent acts) or agreed to in writing, shall any Contributor be
*       liable to You for damages, including any direct, indirect, special,
*       incidental, or consequential damages of any character arising as a
*       result of this License or out of the use or inability to use the
*       Work (including but not limited to damages for loss of goodwill,
*       work stoppage, computer failure or malfunction, or any and all
*       other commercial damages or losses), even if such Contributor
*       has been advised of the possibility of such damages.
*
*    9. Accepting Warranty or Additional Liability. While redistributing
*       the Work or Derivative Works thereof, You may choose to offer,
*       and charge a fee for, acceptance of support, warranty, indemnity,
*       or other liability obligations and/or rights consistent with this
*       License. However, in accepting such obligations, You may act only
*       on Your own behalf and on Your sole responsibility, not on behalf
*       of any other Contributor, and only if You agree to indemnify,
*       defend, and hold each Contributor harmless for any liability
*       incurred by, or claims asserted against, such Contributor by reason
*       of your accepting any such warranty or additional liability.
*
*    END OF TERMS AND CONDITIONS
*
*    APPENDIX: How to apply the Apache License to your work.
*
*       To apply the Apache License to your work, attach the following
*       boilerplate notice, with the fields enclosed by brackets "{}"
*       replaced with your own identifying information. (Don't include
*       the brackets!)  The text should be enclosed in the appropriate
*       comment syntax for the file format. We also recommend that a
*       file or class name and description of purpose be included on the
*       same "printed page" as the copyright notice for easier
*       identification within third-party archives.
*
*    Copyright {yyyy} {name of copyright owner}
*
*    Licensed under the Apache License, Version 2.0 (the "License");
*    you may not use this file except in compliance with the License.
*    You may obtain a copy of the License at
*
*        http://www.apache.org/licenses/LICENSE-2.0
*
*    Unless required by applicable law or agreed to in writing, software
*    distributed under the License is distributed on an "AS IS" BASIS,
*    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
*    See the License for the specific language governing permissions and
*    limitations under the License.
*
* ============================================================================
* regenerator-runtime 0.13.11  -  MIT
*
* ============================================================================
*
* MIT License
*
* Copyright (c) 2014-present, Facebook, Inc.
*
* Permission is hereby granted, free of charge, to any person obtaining a copy
* of this software and associated documentation files (the "Software"), to deal
* in the Software without restriction, including without limitation the rights
* to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
* copies of the Software, and to permit persons to whom the Software is
* furnished to do so, subject to the following conditions:
*
* The above copyright notice and this permission notice shall be included in all
* copies or substantial portions of the Software.
*
* THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
* IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
* FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
* AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
* LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
* OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
* SOFTWARE.
*
* Generated by tools/app2abap.mjs. Change the sources and run
* 'npm run build' to regenerate; CI fails any manual edit here.
* =====================================================================
CLASS z2ui5_cl_cci_lib_tess DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! @parameter result | the text of this class - see the header
    CLASS-METHODS get
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

    CLASS-METHODS part_01
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS z2ui5_cl_cci_lib_tess IMPLEMENTATION.

  METHOD get.

    result = part_01( ).

  ENDMETHOD.

  METHOD part_01.

    result = `/*! tesseract.js 7.0.0 - Apache-2.0` && |\n| &&
             ` * copyright notice that is included in or attached to the work` && |\n| &&
             ` * copyright license to reproduce, prepare Derivative Works of,` && |\n| &&
             ` * (c) You must retain, in the Source form of any Derivative Works` && |\n| &&
             ` * Copyright {yyyy} {name of copyright owner}` && |\n| &&
             ` * Copyright (c) 2014-present, Facebook, Inc.` && |\n| &&
             ` * The licence texts: the header of the ABAP class that serves this file, and` && |\n| &&
             ` * LICENSES-THIRD-PARTY.txt of https://github.com/abap2UI5-addons/custom-controls */` && |\n| &&
             `var z2ui5CciTesseract=(()=>{var et=Object.create;var J=Object.defineProperty;var tt=Object.getOwnPropertyDescriptor;var rt=Object.getOwnPropertyNames;var nt=Object.getPrototypeOf,ot=Object.prototype.h` &&
             `asOwnProperty;var le=(r=>typeof require<"u"?require:typeof Proxy<"u"?new Proxy(r,{get:(o,s)=>(typeof require<"u"?require:o)[s]}):r)(function(r){if(typeof require<"u")return require.apply(this,argument` &&
             `s);throw Error('Dynamic require of "'+r+'" is not supported')});var p=(r,o)=>()=>{try{return o||r((o={exports:{}}).exports,o),o.exports}catch(s){throw o=0,s}},it=(r,o)=>{for(var s in o)J(r,s,{get:o[s]` &&
             `,enumerable:!0})},ue=(r,o,s,l)=>{if(o&&typeof o=="object"||typeof o=="function")for(let u of rt(o))!ot.call(r,u)&&u!==s&&J(r,u,{get:()=>o[u],enumerable:!(l=tt(o,u))||l.enumerable});return r};var st=(r` &&
             `,o,s)=>(s=r!=null?et(nt(r)):{},ue(o||!r||!r.__esModule?J(s,"default",{value:r,enumerable:!0}):s,r)),at=r=>ue(J({},"__esModule",{value:!0}),r);var fe=p(($t,re)=>{var te=function(r){"use strict";var o=O` &&
             `bject.prototype,s=o.hasOwnProperty,l=Object.defineProperty||function(t,e,n){t[e]=n.value},u,T=typeof Symbol=="function"?Symbol:{},S=T.iterator||"@@iterator",v=T.asyncIterator||"@@asyncIterator",E=T.to` &&
             `StringTag||"@@toStringTag";function w(t,e,n){return Object.defineProperty(t,e,{value:n,enumerable:!0,configurable:!0,writable:!0}),t[e]}try{w({},"")}catch{w=function(e,n,a){return e[n]=a}}function j(t` &&
             `,e,n,a){var i=e&&e.prototype instanceof k?e:k,c=Object.create(i.prototype),y=new F(a||[]);return l(c,"_invoke",{value:$(t,n,y)}),c}r.wrap=j;function f(t,e,n){try{return{type:"normal",arg:t.call(e,n)}}` &&
             `catch(a){return{type:"throw",arg:a}}}var g="suspendedStart",N="suspendedYield",I="executing",O="completed",h={};function k(){}function m(){}function _(){}var U={};w(U,S,function(){return this});var D=` &&
             `Object.getPrototypeOf,q=D&&D(D(W([])));q&&q!==o&&s.call(q,S)&&(U=q);var R=_.prototype=k.prototype=Object.create(U);m.prototype=_,l(R,"constructor",{value:_,configurable:!0}),l(_,"constructor",{value:m` &&
             `,configurable:!0}),m.displayName=w(_,E,"GeneratorFunction");function K(t){["next","throw","return"].forEach(function(e){w(t,e,function(n){return this._invoke(e,n)})})}r.isGeneratorFunction=function(t)` &&
             `{var e=typeof t=="function"&&t.constructor;return e?e===m||(e.displayName||e.name)==="GeneratorFunction":!1},r.mark=function(t){return Object.setPrototypeOf?Object.setPrototypeOf(t,_):(t.__proto__=_,w` &&
             `(t,E,"GeneratorFunction")),t.prototype=Object.create(R),t},r.awrap=function(t){return{__await:t}};function P(t,e){function n(c,y,d,b){var L=f(t[c],t,y);if(L.type==="throw")b(L.arg);else{var ee=L.arg,z` &&
             `=ee.value;return z&&typeof z=="object"&&s.call(z,"__await")?e.resolve(z.__await).then(function(M){n("next",M,d,b)},function(M){n("throw",M,d,b)}):e.resolve(z).then(function(M){ee.value=M,d(ee)},functi` &&
             `on(M){return n("throw",M,d,b)})}}var a;function i(c,y){function d(){return new e(function(b,L){n(c,y,b,L)})}return a=a?a.then(d,d):d()}l(this,"_invoke",{value:i})}K(P.prototype),w(P.prototype,v,functi` &&
             `on(){return this}),r.AsyncIterator=P,r.async=function(t,e,n,a,i){i===void 0&&(i=Promise);var c=new P(j(t,e,n,a),i);return r.isGeneratorFunction(e)?c:c.next().then(function(y){return y.done?y.value:c.n` &&
             `ext()})};function $(t,e,n){var a=g;return function(c,y){if(a===I)throw new Error("Generator is already running");if(a===O){if(c==="throw")throw y;return x()}for(n.method=c,n.arg=y;;){var d=n.delegate;` &&
             `if(d){var b=H(d,n);if(b){if(b===h)continue;return b}}if(n.method==="next")n.sent=n._sent=n.arg;else if(n.method==="throw"){if(a===g)throw a=O,n.arg;n.dispatchException(n.arg)}else n.method==="return"&` &&
             `&n.abrupt("return",n.arg);a=I;var L=f(t,e,n);if(L.type==="normal"){if(a=n.done?O:N,L.arg===h)continue;return{value:L.arg,done:n.done}}else L.type==="throw"&&(a=O,n.method="throw",n.arg=L.arg)}}}functi` &&
             `on H(t,e){var n=e.method,a=t.iterator[n];if(a===u)return e.delegate=null,n==="throw"&&t.iterator.return&&(e.method="return",e.arg=u,H(t,e),e.method==="throw")||n!=="return"&&(e.method="throw",e.arg=ne` &&
             `w TypeError("The iterator does not provide a '"+n+"' method")),h;var i=f(a,t.iterator,e.arg);if(i.type==="throw")return e.method="throw",e.arg=i.arg,e.delegate=null,h;var c=i.arg;if(!c)return e.method` &&
             `="throw",e.arg=new TypeError("iterator result is not an object"),e.delegate=null,h;if(c.done)e[t.resultName]=c.value,e.next=t.nextLoc,e.method!=="return"&&(e.method="next",e.arg=u);else return c;retur` &&
             `n e.delegate=null,h}K(R),w(R,E,"Generator"),w(R,S,function(){return this}),w(R,"toString",function(){return"[object Generator]"});function X(t){var e={tryLoc:t[0]};1 in t&&(e.catchLoc=t[1]),2 in t&&(e` &&
             `.finallyLoc=t[2],e.afterLoc=t[3]),this.tryEntries.push(e)}function B(t){var e=t.completion||{};e.type="normal",delete e.arg,t.completion=e}function F(t){this.tryEntries=[{tryLoc:"root"}],t.forEach(X,t` &&
             `his),this.reset(!0)}r.keys=function(t){var e=Object(t),n=[];for(var a in e)n.push(a);return n.reverse(),function i(){for(;n.length;){var c=n.pop();if(c in e)return i.value=c,i.done=!1,i}return i.done=` &&
             `!0,i}};function W(t){if(t){var e=t[S];if(e)return e.call(t);if(typeof t.next=="function")return t;if(!isNaN(t.length)){var n=-1,a=function i(){for(;++n<t.length;)if(s.call(t,n))return i.value=t[n],i.d` &&
             `one=!1,i;return i.value=u,i.done=!0,i};return a.next=a}}return{next:x}}r.values=W;function x(){return{value:u,done:!0}}return F.prototype={constructor:F,reset:function(t){if(this.prev=0,this.next=0,th` &&
             `is.sent=this._sent=u,this.done=!1,this.delegate=null,this.method="next",this.arg=u,this.tryEntries.forEach(B),!t)for(var e in this)e.charAt(0)==="t"&&s.call(this,e)&&!isNaN(+e.slice(1))&&(this[e]=u)},` &&
             `stop:function(){this.done=!0;var t=this.tryEntries[0],e=t.completion;if(e.type==="throw")throw e.arg;return this.rval},dispatchException:function(t){if(this.done)throw t;var e=this;function n(b,L){ret` &&
             `urn c.type="throw",c.arg=t,e.next=b,L&&(e.method="next",e.arg=u),!!L}for(var a=this.tryEntries.length-1;a>=0;--a){var i=this.tryEntries[a],c=i.completion;if(i.tryLoc==="root")return n("end");if(i.tryL` &&
             `oc<=this.prev){var y=s.call(i,"catchLoc"),d=s.call(i,"finallyLoc");if(y&&d){if(this.prev<i.catchLoc)return n(i.catchLoc,!0);if(this.prev<i.finallyLoc)return n(i.finallyLoc)}else if(y){if(this.prev<i.c` &&
             `atchLoc)return n(i.catchLoc,!0)}else if(d){if(this.prev<i.finallyLoc)return n(i.finallyLoc)}else throw new Error("try statement without catch or finally")}}},abrupt:function(t,e){for(var n=this.tryEnt` &&
             `ries.length-1;n>=0;--n){var a=this.tryEntries[n];if(a.tryLoc<=this.prev&&s.call(a,"finallyLoc")&&this.prev<a.finallyLoc){var i=a;break}}i&&(t==="break"||t==="continue")&&i.tryLoc<=e&&e<=i.finallyLoc&&` &&
             `(i=null);var c=i?i.completion:{};return c.type=t,c.arg=e,i?(this.method="next",this.next=i.finallyLoc,h):this.complete(c)},complete:function(t,e){if(t.type==="throw")throw t.arg;return t.type==="break` &&
             `"||t.type==="continue"?this.next=t.arg:t.type==="return"?(this.rval=this.arg=t.arg,this.method="return",this.next="end"):t.type==="normal"&&e&&(this.next=e),h},finish:function(t){for(var e=this.tryEnt` &&
             `ries.length-1;e>=0;--e){var n=this.tryEntries[e];if(n.finallyLoc===t)return this.complete(n.completion,n.afterLoc),B(n),h}},catch:function(t){for(var e=this.tryEntries.length-1;e>=0;--e){var n=this.tr` &&
             `yEntries[e];if(n.tryLoc===t){var a=n.completion;if(a.type==="throw"){var i=a.arg;B(n)}return i}}throw new Error("illegal catch attempt")},delegateYield:function(t,e,n){return this.delegate={iterator:W` &&
             `(t),resultName:e,nextLoc:n},this.method==="next"&&(this.arg=u),h}},r}(typeof re=="object"?re.exports:{});try{regeneratorRuntime=te}catch{typeof globalThis=="object"?globalThis.regeneratorRuntime=te:Fu` &&
             `nction("r","regeneratorRuntime = r")(te)}});var V=p((Bt,pe)=>{"use strict";pe.exports=(r,o)=>``${r}-${o}-${Math.random().toString(16).slice(3,8)}``});var ne=p((Ft,he)=>{"use strict";var ct=V(),de=0;he` &&
             `.exports=({id:r,action:o,payload:s={}})=>{let l=r;return typeof l>"u"&&(l=ct("Job",de),de+=1),{id:l,action:o,payload:s}}});var Z=p(Y=>{"use strict";var oe=!1;Y.logging=oe;Y.setLogging=r=>{oe=r};Y.log=` &&
             `(...r)=>oe?console.log.apply(Y,r):null});var ve=p((me,ye)=>{"use strict";var lt=ne(),{log:Q}=Z(),ut=V(),ge=0;ye.exports=()=>{let r=ut("Scheduler",ge),o={},s={},l=[];ge+=1;let u=()=>l.length,T=()=>Obje` &&
             `ct.keys(o).length,S=()=>{if(l.length!==0){let f=Object.keys(o);for(let g=0;g<f.length;g+=1)if(typeof s[f[g]]>"u"){l[0](o[f[g]]);break}}},v=(f,g)=>new Promise((N,I)=>{let O=lt({action:f,payload:g});l.p` &&
             `ush(async h=>{l.shift(),s[h.id]=O;try{N(await h[f].apply(me,[...g,O.id]))}catch(k){I(k)}finally{delete s[h.id],S()}}),Q(``[${r}]: Add ${O.id} to JobQueue``),Q(``[${r}]: JobQueue length=${l.length}``),` &&
             `S()});return{addWorker:f=>(o[f.id]=f,Q(``[${r}]: Add ${f.id}``),Q(``[${r}]: Number of workers=${T()}``),S(),f.id),addJob:async(f,...g)=>{if(T()===0)throw Error(``[${r}]: You need to have at least one ` &&
             `worker before adding jobs``);return v(f,g)},terminate:async()=>{Object.keys(o).forEach(async f=>{await o[f].terminate()}),l=[]},getQueueLen:u,getNumWorkers:T}}});var be=p((zt,we)=>{"use strict";we.exp` &&
             `orts=r=>{let o={};return typeof WorkerGlobalScope<"u"?o.type="webworker":typeof document=="object"?o.type="browser":typeof process=="object"&&typeof le=="function"&&(o.type="node"),typeof r>"u"?o:o[r]` &&
             `}});var ke=p((Kt,Le)=>{"use strict";var ft=be()("type")==="browser",pt=ft?r=>new URL(r,window.location.href).href:r=>r;Le.exports=r=>{let o={...r};return["corePath","workerPath","langPath"].forEach(s=` &&
             `>{r[s]&&(o[s]=pt(o[s]))}),o}});var ie=p((Ht,Se)=>{"use strict";Se.exports={TESSERACT_ONLY:0,LSTM_ONLY:1,TESSERACT_LSTM_COMBINED:2,DEFAULT:3}});var Ee=p((xt,dt)=>{dt.exports={name:"tesseract.js",versio` &&
             `n:"7.0.0",description:"Pure Javascript Multilingual OCR",main:"src/index.js",type:"commonjs",types:"src/index.d.ts",unpkg:"dist/tesseract.min.js",jsdelivr:"dist/tesseract.min.js",scripts:{start:"node ` &&
             `scripts/server.js",build:"rimraf dist && webpack --config scripts/webpack.config.prod.js && rollup -c scripts/rollup.esm.mjs","profile:tesseract":"webpack-bundle-analyzer dist/tesseract-stats.json","p` &&
             `rofile:worker":"webpack-bundle-analyzer dist/worker-stats.json",prepublishOnly:"npm run build",wait:"rimraf dist && wait-on http://localhost:3000/dist/tesseract.min.js",test:"npm-run-all -p -r start t` &&
             `est:all","test:all":"npm-run-all wait test:browser test:node:all","test:browser":"karma start karma.conf.js","test:node":"nyc mocha --exit --bail --require ./scripts/test-helper.mjs","test:node:all":"` &&
             `npm run test:node -- ./tests/*.test.mjs",lint:"eslint src","lint:fix":"eslint --fix src",postinstall:"opencollective-postinstall || true"},browser:{"./src/worker/node/index.js":"./src/worker/browser/i` &&
             `ndex.js"},author:"",contributors:["jeromewu"],license:"Apache-2.0",devDependencies:{"@babel/core":"^7.21.4","@babel/eslint-parser":"^7.21.3","@babel/preset-env":"^7.21.4","@rollup/plugin-commonjs":"^2` &&
             `4.1.0",acorn:"^8.8.2","babel-loader":"^9.1.2",buffer:"^6.0.3",cors:"^2.8.5",eslint:"^7.32.0","eslint-config-airbnb-base":"^14.2.1","eslint-plugin-import":"^2.27.5","expect.js":"^0.3.1",express:"^4.18.` &&
             `2",mocha:"^10.2.0","npm-run-all":"^4.1.5",karma:"^6.4.2","karma-chrome-launcher":"^3.2.0","karma-firefox-launcher":"^2.1.2","karma-mocha":"^2.0.1","karma-webpack":"^5.0.0",nyc:"^15.1.0",rimraf:"^5.0.0` &&
             `",rollup:"^3.20.7","wait-on":"^7.0.1",webpack:"^5.79.0","webpack-bundle-analyzer":"^4.8.0","webpack-cli":"^5.0.1","webpack-dev-middleware":"^6.0.2","rollup-plugin-sourcemaps":"^0.6.3"},dependencies:{"` &&
             `bmp-js":"^0.1.0","idb-keyval":"^6.2.0","is-url":"^1.2.4","node-fetch":"^2.6.9","opencollective-postinstall":"^2.0.3","regenerator-runtime":"^0.13.3","tesseract.js-core":"^7.0.0","wasm-feature-detect":` &&
             `"^1.8.0",zlibjs:"^0.3.1"},overrides:{"@rollup/pluginutils":"^5.0.2"},repository:{type:"git",url:"https://github.com/naptha/tesseract.js.git"},bugs:{url:"https://github.com/naptha/tesseract.js/issues"}` &&
             `,homepage:"https://github.com/naptha/tesseract.js",collective:{type:"opencollective",url:"https://opencollective.com/tesseractjs"}}});var Ae=p((Jt,Oe)=>{"use strict";Oe.exports={workerBlobURL:!0,logge` &&
             `r:()=>{}}});var _e=p((Vt,Te)=>{"use strict";var ht=Ee().version,gt=Ae();Te.exports={...gt,workerPath:``https://cdn.jsdelivr.net/npm/tesseract.js@v${ht}/dist/worker.min.js``}});var je=p((Zt,Re)=>{"use ` &&
             `strict";Re.exports=({workerPath:r,workerBlobURL:o})=>{let s;if(Blob&&URL&&o){let l=new Blob([``importScripts("${r}");``],{type:"application/javascript"});s=new Worker(URL.createObjectURL(l))}else s=ne` &&
             `w Worker(r);return s}});var Ie=p((Qt,Ne)=>{"use strict";Ne.exports=r=>{r.terminate()}});var Me=p((Xt,Pe)=>{"use strict";Pe.exports=(r,o)=>{r.onmessage=({data:s})=>{o(s)}}});var qe=p((er,Ce)=>{"use str` &&
             `ict";Ce.exports=async(r,o)=>{r.postMessage(o)}});var Ue=p((tr,Ge)=>{"use strict";var se=r=>new Promise((o,s)=>{let l=new FileReader;l.onload=()=>{o(l.result)},l.onerror=({target:{error:{code:u}}})=>{s`.
    result = result &&
             `(Error(``File could not be read! Code=${u}``))},l.readAsArrayBuffer(r)}),ae=async r=>{let o=r;if(typeof r>"u")return"undefined";if(typeof r=="string")/data:image\/([a-zA-Z]*);base64,([^"]*)/.test(r)?o` &&
             `=atob(r.split(",")[1]).split("").map(s=>s.charCodeAt(0)):o=await(await fetch(r)).arrayBuffer();else if(typeof HTMLElement<"u"&&r instanceof HTMLElement)r.tagName==="IMG"&&(o=await ae(r.src)),r.tagName` &&
             `==="VIDEO"&&(o=await ae(r.poster)),r.tagName==="CANVAS"&&await new Promise(s=>{r.toBlob(async l=>{o=await se(l),s()})});else if(typeof OffscreenCanvas<"u"&&r instanceof OffscreenCanvas){let s=await r.` &&
             `convertToBlob();o=await se(s)}else(r instanceof File||r instanceof Blob)&&(o=await se(r));return new Uint8Array(o)};Ge.exports=ae});var $e=p((rr,De)=>{"use strict";var mt=_e(),yt=je(),vt=Ie(),wt=Me(),` &&
             `bt=qe(),Lt=Ue();De.exports={defaultOptions:mt,spawnWorker:yt,terminateWorker:vt,onMessage:wt,send:bt,loadImage:Lt}});var ce=p((nr,ze)=>{"use strict";var kt=ke(),A=ne(),{log:Be}=Z(),St=V(),C=ie(),{defa` &&
             `ultOptions:Et,spawnWorker:Ot,terminateWorker:At,onMessage:Tt,loadImage:Fe,send:_t}=$e(),We=0;ze.exports=async(r="eng",o=C.LSTM_ONLY,s={},l={})=>{let u=St("Worker",We),{logger:T,errorHandler:S,...v}=kt` &&
             `({...Et,...s}),E={},w=typeof r=="string"?r.split("+"):r,j=o,f=l,g=[C.DEFAULT,C.LSTM_ONLY].includes(o)&&!v.legacyCore,N,I,O=new Promise((t,e)=>{I=t,N=e}),h=t=>{N(t.message)},k=Ot(v);k.onerror=h,We+=1;l` &&
             `et m=({id:t,action:e,payload:n})=>new Promise((a,i)=>{Be(``[${u}]: Start ${t}, action=${e}``);let c=``${e}-${t}``;E[c]={resolve:a,reject:i},_t(k,{workerId:u,jobId:t,action:e,payload:n})}),_=()=>consol` &&
             `e.warn("``load`` is depreciated and should be removed from code (workers now come pre-loaded)"),U=t=>m(A({id:t,action:"load",payload:{options:{lstmOnly:g,corePath:v.corePath,logging:v.logging}}})),D=(` &&
             `t,e,n)=>m(A({id:n,action:"FS",payload:{method:"writeFile",args:[t,e]}})),q=(t,e)=>m(A({id:e,action:"FS",payload:{method:"readFile",args:[t,{encoding:"utf8"}]}})),R=(t,e)=>m(A({id:e,action:"FS",payload` &&
             `:{method:"unlink",args:[t]}})),K=(t,e,n)=>m(A({id:n,action:"FS",payload:{method:t,args:e}})),P=(t,e)=>m(A({id:e,action:"loadLanguage",payload:{langs:t,options:{langPath:v.langPath,dataPath:v.dataPath,` &&
             `cachePath:v.cachePath,cacheMethod:v.cacheMethod,gzip:v.gzip,lstmOnly:[C.DEFAULT,C.LSTM_ONLY].includes(j)&&!v.legacyLang}}})),$=(t,e,n,a)=>m(A({id:a,action:"initialize",payload:{langs:t,oem:e,config:n}` &&
             `})),H=(t="eng",e,n,a)=>{if(g&&[C.TESSERACT_ONLY,C.TESSERACT_LSTM_COMBINED].includes(e))throw Error("Legacy model requested but code missing.");let i=e||j;j=i;let c=n||f;f=c;let d=(typeof t=="string"?t` &&
             `.split("+"):t).filter(b=>!w.includes(b));return w.push(...d),d.length>0?P(d,a).then(()=>$(t,i,c,a)):$(t,i,c,a)},X=(t={},e)=>m(A({id:e,action:"setParameters",payload:{params:t}})),B=async(t,e={},n={tex` &&
             `t:!0},a)=>m(A({id:a,action:"recognize",payload:{image:await Fe(t),options:e,output:n}})),F=async(t,e)=>{if(g)throw Error("``worker.detect`` requires Legacy model, which was not loaded.");return m(A({i` &&
             `d:e,action:"detect",payload:{image:await Fe(t)}}))},W=async()=>(k!==null&&(At(k),k=null),Promise.resolve());Tt(k,({workerId:t,jobId:e,status:n,action:a,data:i})=>{let c=``${a}-${e}``;if(n==="resolve")` &&
             `Be(``[${t}]: Complete ${e}``),E[c].resolve({jobId:e,data:i}),delete E[c];else if(n==="reject")if(E[c].reject(i),delete E[c],a==="load"&&N(i),S)S(i);else throw Error(i);else n==="progress"&&T({...i,use` &&
             `rJobId:e})});let x={id:u,worker:k,load:_,writeText:D,readText:q,removeFile:R,FS:K,reinitialize:H,setParameters:X,recognize:B,detect:F,terminate:W};return U().then(()=>P(r)).then(()=>$(r,o,l)).then(()=` &&
             `>I(x)).catch(()=>{}),O}});var He=p((or,Ke)=>{"use strict";var Ye=ce(),Rt=async(r,o,s)=>{let l=await Ye(o,1,s);return l.recognize(r).finally(async()=>{await l.terminate()})},jt=async(r,o)=>{let s=await` &&
             ` Ye("osd",0,o);return s.detect(r).finally(async()=>{await s.terminate()})};Ke.exports={recognize:Rt,detect:jt}});var Je=p((ir,xe)=>{"use strict";xe.exports={AFR:"afr",AMH:"amh",ARA:"ara",ASM:"asm",AZE` &&
             `:"aze",AZE_CYRL:"aze_cyrl",BEL:"bel",BEN:"ben",BOD:"bod",BOS:"bos",BUL:"bul",CAT:"cat",CEB:"ceb",CES:"ces",CHI_SIM:"chi_sim",CHI_TRA:"chi_tra",CHR:"chr",CYM:"cym",DAN:"dan",DEU:"deu",DZO:"dzo",ELL:"el` &&
             `l",ENG:"eng",ENM:"enm",EPO:"epo",EST:"est",EUS:"eus",FAS:"fas",FIN:"fin",FRA:"fra",FRK:"frk",FRM:"frm",GLE:"gle",GLG:"glg",GRC:"grc",GUJ:"guj",HAT:"hat",HEB:"heb",HIN:"hin",HRV:"hrv",HUN:"hun",IKU:"ik` &&
             `u",IND:"ind",ISL:"isl",ITA:"ita",ITA_OLD:"ita_old",JAV:"jav",JPN:"jpn",KAN:"kan",KAT:"kat",KAT_OLD:"kat_old",KAZ:"kaz",KHM:"khm",KIR:"kir",KOR:"kor",KUR:"kur",LAO:"lao",LAT:"lat",LAV:"lav",LIT:"lit",M` &&
             `AL:"mal",MAR:"mar",MKD:"mkd",MLT:"mlt",MSA:"msa",MYA:"mya",NEP:"nep",NLD:"nld",NOR:"nor",ORI:"ori",PAN:"pan",POL:"pol",POR:"por",PUS:"pus",RON:"ron",RUS:"rus",SAN:"san",SIN:"sin",SLK:"slk",SLV:"slv",S` &&
             `PA:"spa",SPA_OLD:"spa_old",SQI:"sqi",SRP:"srp",SRP_LATN:"srp_latn",SWA:"swa",SWE:"swe",SYR:"syr",TAM:"tam",TEL:"tel",TGK:"tgk",TGL:"tgl",THA:"tha",TIR:"tir",TUR:"tur",UIG:"uig",UKR:"ukr",URD:"urd",UZB` &&
             `:"uzb",UZB_CYRL:"uzb_cyrl",VIE:"vie",YID:"yid"}});var Ze=p((sr,Ve)=>{"use strict";Ve.exports={OSD_ONLY:"0",AUTO_OSD:"1",AUTO_ONLY:"2",AUTO:"3",SINGLE_COLUMN:"4",SINGLE_BLOCK_VERT_TEXT:"5",SINGLE_BLOCK` &&
             `:"6",SINGLE_LINE:"7",SINGLE_WORD:"8",CIRCLE_WORD:"9",SINGLE_CHAR:"10",SPARSE_TEXT:"11",SPARSE_TEXT_OSD:"12",RAW_LINE:"13"}});var Xe=p((ar,Qe)=>{"use strict";fe();var Nt=ve(),It=ce(),Pt=He(),Mt=Je(),Ct` &&
             `=ie(),qt=Ze(),{setLogging:Gt}=Z();Qe.exports={languages:Mt,OEM:Ct,PSM:qt,createScheduler:Nt,createWorker:It,setLogging:Gt,...Pt}});var Ut={};it(Ut,{OEM:()=>G.OEM,PSM:()=>G.PSM,createWorker:()=>G.creat` &&
             `eWorker});var G=st(Xe(),1);return at(Ut)})();` && |\n|.

  ENDMETHOD.

ENDCLASS.
