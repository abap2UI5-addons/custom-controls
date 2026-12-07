* =====================================================================
* GENERATED FILE - DO NOT EDIT
* lib/diff2html.js - diff2html@3.8.1 tools/diff2html-entry.mjs
* Licence: MIT - the text is in LICENSES-THIRD-PARTY.txt of
* abap2UI5-addons/custom-controls.
* An esbuild bundle of that file and what it imports, as a terser print.
* Served as z2ui5-name=lib/diff2html.js, hash 82f95d6aebc13ccc.
*
* The copyright notices and licence texts of what this file carries:
*
* ============================================================================
* diff2html 3.8.1  -  MIT
* https://diff2html.xyz
* ============================================================================
*
* Copyright 2014-2016 Rodrigo Fernandes https://rtfpessoa.github.io/
*
* Permission is hereby granted, free of charge, to any person obtaining a copy of this software and
* associated
* documentation files (the "Software"), to deal in the Software without restriction, including without
* limitation the
* rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the
* Software, and to permit
* persons to whom the Software is furnished to do so, subject to the following conditions:
*
* The above copyright notice and this permission notice shall be included in all copies or substantial
* portions of the
* Software.
*
* THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT
* NOT LIMITED TO THE
* WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT
* SHALL THE AUTHORS OR
* COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF
* CONTRACT, TORT OR
* OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
* THE SOFTWARE.
*
* ============================================================================
* @profoundlogic/hogan 3.0.4  -  Apache-2.0
* https://github.com/ProfoundLogic/hogan.js-ProfoundLogic#readme
* ============================================================================
*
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
* ============================================================================
* diff 9.0.0  -  BSD-3-Clause
*
* ============================================================================
*
* BSD 3-Clause License
*
* Copyright (c) 2009-2015, Kevin Decker <kpdecker@gmail.com>
* All rights reserved.
*
* Redistribution and use in source and binary forms, with or without
* modification, are permitted provided that the following conditions are met:
*
* 1. Redistributions of source code must retain the above copyright notice, this
*    list of conditions and the following disclaimer.
*
* 2. Redistributions in binary form must reproduce the above copyright notice,
*    this list of conditions and the following disclaimer in the documentation
*    and/or other materials provided with the distribution.
*
* 3. Neither the name of the copyright holder nor the names of its
*    contributors may be used to endorse or promote products derived from
*    this software without specific prior written permission.
*
* THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
* AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
* IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
* DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
* FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
* DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
* SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
* CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
* OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
* OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
*
* Generated by tools/app2abap.mjs. Change the sources and run
* 'npm run build' to regenerate; CI fails any manual edit here.
* =====================================================================
CLASS z2ui5_cl_cci_lib_difhtml DEFINITION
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


CLASS z2ui5_cl_cci_lib_difhtml IMPLEMENTATION.

  METHOD get.

    result = part_01( ).

  ENDMETHOD.

  METHOD part_01.

    result = `/*! diff2html 3.8.1 - MIT` && |\n| &&
             ` * Copyright 2014-2016 Rodrigo Fernandes https://rtfpessoa.github.io/` && |\n| &&
             ` * COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR` && |\n| &&
             ` * copyright notice that is included in or attached to the work` && |\n| &&
             ` * copyright license to reproduce, prepare Derivative Works of,` && |\n| &&
             ` * (c) You must retain, in the Source form of any Derivative Works` && |\n| &&
             ` * Copyright (c) 2009-2015, Kevin Decker <kpdecker@gmail.com>` && |\n| &&
             ` * The licence texts: the header of the ABAP class that serves this file, and` && |\n| &&
             ` * LICENSES-THIRD-PARTY.txt of https://github.com/abap2UI5-addons/custom-controls */` && |\n| &&
             `var z2ui5CciDiff2Html=(()=>{var kt=Object.create;var Se=Object.defineProperty;var At=Object.getOwnPropertyDescriptor;var Rt=Object.getOwnPropertyNames;var jt=Object.getPrototypeOf,Bt=Object.prototype.` &&
             `hasOwnProperty;var ke=(i,n)=>()=>{try{return n||i((n={exports:{}}).exports,n),n.exports}catch(t){throw n=0,t}},$t=(i,n)=>{for(var t in n)Se(i,t,{get:n[t],enumerable:!0})},dt=(i,n,t,e)=>{if(n&&typeof n` &&
             `=="object"||typeof n=="function")for(let r of Rt(n))!Bt.call(i,r)&&r!==t&&Se(i,r,{get:()=>n[r],enumerable:!(e=At(n,r))||e.enumerable});return i};var ct=(i,n,t)=>(t=i!=null?kt(jt(i)):{},dt(n||!i||!i.__` &&
             `esModule?Se(t,"default",{value:i,enumerable:!0}):t,i)),_t=i=>dt(Se({},"__esModule",{value:!0}),i);var It=ke(lt=>{(function(i){var n=/\S/,t=/\"/g,e=/\n/g,r=/\r/g,l=/\\/g,s=/\u2028/,o=/\u2029/;i.tags={"` &&
             `#":1,"^":2,"<":3,$:4,"/":5,"!":6,">":7,"=":8,_v:9,"{":10,"&":11,_t:12},i.scan=function(p,x){var S=p.length,U=0,_=1,te=2,D=U,Q=null,A=null,G="",W=[],X=!1,H=0,ne=0,z="{{",q="}}";function ie(){G.length>0` &&
             `&&(W.push({tag:"_t",text:new String(G)}),G="")}function y(){for(var j=!0,k=ne;k<W.length;k++)if(j=i.tags[W[k].tag]<i.tags._v||W[k].tag=="_t"&&W[k].text.match(n)===null,!j)return!1;return j}function L(` &&
             `j,k){if(ie(),j&&y())for(var R=ne,B;R<W.length;R++)W[R].text&&((B=W[R+1])&&B.tag==">"&&(B.indent=W[R].text.toString()),W.splice(R,1));else k||W.push({tag:``\n``});X=!1,ne=W.length}function N(j,k){var R` &&
             `="="+q,B=j.indexOf(R,k),re=f(j.substring(j.indexOf("=",k)+1,B)).split(" ");return z=re[0],q=re[re.length-1],B+R.length-1}for(x&&(x=x.split(" "),z=x[0],q=x[1]),H=0;H<S;H++)D==U?h(z,p,H)?(--H,ie(),D=_):` &&
             `p.charAt(H)==``\n``?L(X):G+=p.charAt(H):D==_?(H+=z.length-1,A=i.tags[p.charAt(H+1)],Q=A?p.charAt(H+1):"_v",Q=="="?(H=N(p,H),D=U):(A&&H++,D=te),X=H):h(q,p,H)?(W.push({tag:Q,n:f(G),otag:z,ctag:q,i:Q=="/` &&
             `"?X-z.length:H+q.length}),G="",H+=q.length-1,D=U,Q=="{"&&(q=="}}"?H++:a(W[W.length-1]))):G+=p.charAt(H);return L(X,!0),W};function a(u){u.n.substr(u.n.length-1)==="}"&&(u.n=u.n.substring(0,u.n.length-` &&
             `1))}function f(u){return u.trim?u.trim():u.replace(/^\s*|\s*$/g,"")}function h(u,p,x){if(p.charAt(x)!=u.charAt(0))return!1;for(var S=1,U=u.length;S<U;S++)if(p.charAt(x+S)!=u.charAt(S))return!1;return!` &&
             `0}var v={_t:!0,"\n":!0,$:!0,"/":!0};function d(u,p,x,S){var U=[],_=null,te=null,D=null;for(te=x[x.length-1];u.length>0;){if(D=u.shift(),te&&te.tag=="<"&&!(D.tag in v))throw new Error("Illegal content ` &&
             `in < super tag.");if(i.tags[D.tag]<=i.tags.$||c(D,S))x.push(D),D.nodes=d(u,D.tag,x,S);else if(D.tag=="/"){if(x.length===0)throw new Error("Closing tag without opener: /"+D.n);if(_=x.pop(),D.n!=_.n&&!m` &&
             `(D.n,_.n,S))throw new Error("Nesting error: "+_.n+" vs. "+D.n);return _.end=D.i,U}else D.tag==``\n``&&(D.last=u.length==0||u[0].tag==``\n``);U.push(D)}if(x.length>0)throw new Error("missing closing ta` &&
             `g: "+x.pop().n);return U}function c(u,p){for(var x=0,S=p.length;x<S;x++)if(p[x].o==u.n)return u.tag="#",!0}function m(u,p,x){for(var S=0,U=x.length;S<U;S++)if(x[S].c==u&&x[S].o==p)return!0}function b(` &&
             `u){var p=[];for(var x in u)p.push('"'+g(x)+'": function(c,p,t,i) {'+u[x]+"}");return"{ "+p.join(",")+" }"}function w(u){var p=[];for(var x in u.partials)p.push('"'+g(x)+'":{name:"'+g(u.partials[x].nam` &&
             `e)+'", '+w(u.partials[x])+"}");return"partials: {"+p.join(",")+"}, subs: "+b(u.subs)}i.stringify=function(u,p,x){return"{code: function (c,p,i) { "+i.wrapMain(u.code)+" },"+w(u)+"}"};var P=0;i.generat` &&
             `e=function(u,p,x){P=0;var S={code:"",subs:{},partials:{}};return i.walk(u,S),x.asString?this.stringify(S,p,x):this.makeTemplate(S,p,x)},i.wrapMain=function(u){return'var t=this;t.b(i=i||"");'+u+"retur` &&
             `n t.fl();"},i.template=i.Template,i.makeTemplate=function(u,p,x){var S=this.makePartials(u);return S.code=new Function("c","p","i",this.wrapMain(u.code)),new this.template(S,p,this,x)},i.makePartials=` &&
             `function(u){var p,x={subs:{},partials:u.partials,name:u.name};for(p in x.partials)x.partials[p]=this.makePartials(x.partials[p]);for(p in u.subs)x.subs[p]=new Function("c","p","t","i",u.subs[p]);retur` &&
             `n x};function g(u){return u.replace(l,"\\\\").replace(t,'\\"').replace(e,"\\n").replace(r,"\\r").replace(s,"\\u2028").replace(o,"\\u2029")}function C(u){return~u.indexOf(".")?"d":"f"}function T(u,p){v` &&
             `ar x="<"+(p.prefix||""),S=x+u.n+P++;return p.partials[S]={name:u.n,partials:{}},p.code+='t.b(t.rp("'+g(S)+'",c,p,"'+(u.indent||"")+'"));',S}i.codegen={"#":function(u,p){p.code+="if(t.s(t."+C(u.n)+'("'` &&
             `+g(u.n)+'",c,p,1),c,p,0,'+u.i+","+u.end+',"'+u.otag+" "+u.ctag+'")){t.rs(c,p,function(c,p,t){',i.walk(u.nodes,p),p.code+="});c.pop();}"},"^":function(u,p){p.code+="if(!t.s(t."+C(u.n)+'("'+g(u.n)+'",c,` &&
             `p,1),c,p,1,0,0,"")){',i.walk(u.nodes,p),p.code+="};"},">":T,"<":function(u,p){var x={partials:{},code:"",subs:{},inPartial:!0};i.walk(u.nodes,x);var S=p.partials[T(u,p)];S.subs=x.subs,S.partials=x.par` &&
             `tials},$:function(u,p){var x={subs:{},code:"",partials:p.partials,prefix:u.n};i.walk(u.nodes,x),p.subs[u.n]=x.code,p.inPartial||(p.code+='t.sub("'+g(u.n)+'",c,p,i);')},"\n":function(u,p){p.code+=V('"\` &&
             `\n"'+(u.last?"":" + i"))},_v:function(u,p){p.code+="t.b(t.v(t."+C(u.n)+'("'+g(u.n)+'",c,p,0)));'},_t:function(u,p){p.code+=V('"'+g(u.text)+'"')},"{":E,"&":E};function E(u,p){p.code+="t.b(t.t(t."+C(u.n` &&
             `)+'("'+g(u.n)+'",c,p,0)));'}function V(u){return"t.b("+u+");"}i.walk=function(u,p){for(var x,S=0,U=u.length;S<U;S++)x=i.codegen[u[S].tag],x&&x(u[S],p);return p},i.parse=function(u,p,x){return x=x||{},` &&
             `d(u,"",[],x.sectionTags||[])},i.cache={},i.cacheKey=function(u,p){return[u,!!p.asString,!!p.disableLambda,p.delimiters,!!p.modelGet].join("||")},i.compile=function(u,p){p=p||{};var x=i.cacheKey(u,p),S` &&
             `=this.cache[x];if(S){var U=S.partials;for(var _ in U)delete U[_].instance;return S}return S=this.generate(this.parse(this.scan(u,p.delimiters),u,p),u,p),this.cache[x]=S}})(typeof lt<"u"?lt:Hogan)});va` &&
             `r Ht=ke(at=>{var Cn={};(function(i){i.Template=function(d,c,m,b){d=d||{},this.r=d.code||this.r,this.c=m,this.options=b||{},this.text=c||"",this.partials=d.partials||{},this.subs=d.subs||{},this.buf=""` &&
             `},i.Template.prototype={r:function(d,c,m){return""},v:h,t:f,render:function(c,m,b){return this.ri([c],m||{},b)},ri:function(d,c,m){return this.r(d,c,m)},ep:function(d,c){var m=this.partials[d],b=c[m.n` &&
             `ame];if(m.instance&&m.base==b)return m.instance;if(typeof b=="string"){if(!this.c)throw new Error("No compiler available.");b=this.c.compile(b,this.options)}if(!b)return null;if(this.partials[d].base=` &&
             `b,m.subs){c.stackText||(c.stackText={});for(key in m.subs)c.stackText[key]||(c.stackText[key]=this.activeSub!==void 0&&c.stackText[this.activeSub]?c.stackText[this.activeSub]:this.text);b=t(b,m.subs,m` &&
             `.partials,this.stackSubs,this.stackPartials,c.stackText)}return this.partials[d].instance=b,b},rp:function(d,c,m,b){var w=this.ep(d,m);return w?w.ri(c,m,b):""},rs:function(d,c,m){var b=d[d.length-1];i` &&
             `f(!v(b)){m(d,c,this);return}for(var w=0;w<b.length;w++)d.push(b[w]),m(d,c,this),d.pop()},s:function(d,c,m,b,w,P,g){var C;return v(d)&&d.length===0?!1:(typeof d=="function"&&(d=this.ms(d,c,m,b,w,P,g)),` &&
             `C=!!d,!b&&C&&c&&c.push(typeof d=="object"?d:c[c.length-1]),C)},d:function(d,c,m,b){var w,P=d.split("."),g=this.f(P[0],c,m,b),C=this.options.modelGet,T=null;if(d==="."&&v(c[c.length-2]))g=c[c.length-1]` &&
             `;else for(var E=1;E<P.length;E++)w=n(P[E],g,C),w!==void 0?(T=g,g=w):g="";return b&&!g?!1:(!b&&typeof g=="function"&&(c.push(T),g=this.mv(g,c,m),c.pop()),g)},f:function(d,c,m,b){for(var w=!1,P=null,g=!` &&
             `1,C=this.options.modelGet,T=c.length-1;T>=0;T--)if(P=c[T],w=n(d,P,C),w!==void 0){g=!0;break}return g?(!b&&typeof w=="function"&&(w=this.mv(w,c,m)),w):b?!1:""},ls:function(d,c,m,b,w,P){var g=this.optio` &&
             `ns.delimiters;return this.options.delimiters=P,this.b(this.ct(f(d.call(c,w,m)),c,b)),this.options.delimiters=g,!1},ct:function(d,c,m){if(this.options.disableLambda)throw new Error("Lambda features dis` &&
             `abled.");return this.c.compile(d,this.options).render(c,m)},b:function(d){this.buf+=d},fl:function(){var d=this.buf;return this.buf="",d},ms:function(d,c,m,b,w,P,g){var C,T=c[c.length-1],E=d.call(T);r` &&
             `eturn typeof E=="function"?b?!0:(C=this.activeSub&&this.subsText&&this.subsText[this.activeSub]?this.subsText[this.activeSub]:this.text,this.ls(E,T,c,m,C.substring(w,P),g)):E},mv:function(d,c,m){var b` &&
             `=c[c.length-1],w=d.call(b);return typeof w=="function"?this.ct(f(w.call(b)),b,m):w},sub:function(d,c,m,b){var w=this.subs[d];w&&(this.activeSub=d,w(c,m,this,b),this.activeSub=!1)}};function n(d,c,m){v` &&
             `ar b;return c&&typeof c=="object"&&(c[d]!==void 0?b=c[d]:m&&c.get&&typeof c.get=="function"&&(b=c.get(d))),b}function t(d,c,m,b,w,P){function g(){}g.prototype=d;function C(){}C.prototype=d.subs;var T,` &&
             `E=new g;E.subs=new C,E.subsText={},E.buf="",b=b||{},E.stackSubs=b,E.subsText=P;for(T in c)b[T]||(b[T]=c[T]);for(T in b)E.subs[T]=b[T];w=w||{},E.stackPartials=w;for(T in m)w[T]||(w[T]=m[T]);for(T in w)` &&
             `E.partials[T]=w[T];return E}var e=/&/g,r=/</g,l=/>/g,s=/\'/g,o=/\"/g,a=/[&<>\"\']/;function f(d){return String(d??"")}function h(d){return d=f(d),a.test(d)?d.replace(e,"&amp;").replace(r,"&lt;").repla` &&
             `ce(l,"&gt;").replace(s,"&#39;").replace(o,"&quot;"):d}var v=Array.isArray||function(d){return Object.prototype.toString.call(d)==="[object Array]"}})(typeof at<"u"?at:Cn)});var ot=ke((si,Ot)=>{var Me=` &&
             `It();Me.Template=Ht().Template;Me.template=Me.Template;Ot.exports=Me});var Tn={};$t(Tn,{createTwoFilesPatch:()=>Ze,html:()=>Mt,parse:()=>Ut});var F;(function(i){i.INSERT="insert",i.DELETE="delete",i.C` &&
             `ONTEXT="context"})(F||(F={}));var ut={LINE_BY_LINE:"line-by-line",SIDE_BY_SIDE:"side-by-side"},ht={LINES:"lines",WORDS:"words",NONE:"none"},pt={WORD:"word",CHAR:"char"},se;(function(i){i.AUTO="auto",i` &&
             `.DARK="dark",i.LIGHT="light"})(se||(se={}));function mt(i,n){let t=i.split(".");return t.length>1?t[t.length-1]:n}function bt(i,n){return n.reduce((t,e)=>t||i.startsWith(e),!1)}var Nt=/"(?:[^"\\]|\\.)` &&
             `*"/,Le=``${Nt.source}|[a-ciow]/[^"]+``,gt=``${Nt.source}|[^"]+``,zt=new RegExp(``^diff --git (${Le}) (${Le})$``),vt=i=>i.startsWith("diff --git")||i.startsWith("diff --combined"),wt=/^From (?:[0-9a-f]` &&
             `{40}|[0-9a-f]{64}) Mon Sep 17 00:00:00 2001$/,Gt=new RegExp(``^Binary files (${Le}) and (${Le}) differ$``),Vt=new RegExp(``^Binary files (${gt}) and (${gt}) differ$``),Xt=/\r+$/;function qt(i){var n;l` &&
             `et t=(n=/\r\n|\r|\n/.exec(i))===null||n===void 0?void 0:n[0];return t===``\r\n``?i.split(/\r\n|\n|\r(?!\r*\n)/):t==="\r"?i.split(/\r\n?|\n/):i.split(/\n|\r(?!\r*\n)/)}function Jt(i){let n=/^Binary fil` &&
             `es (.+) differ$/.exec(i);if(!n)return null;let t=n[1],e=null,r=-1;for(let l=t.indexOf(" and ");l!==-1;l=t.indexOf(" and ",l+1)){let s=t.slice(0,l),o=t.slice(l+5),a=0;for(;a<Math.min(s.length,o.length)` &&
             `&&s[s.length-1-a]===o[o.length-1-a];)a++;a>=r&&(e=[s,o],r=a)}return e}var Yt={a:"\x07",b:"\b",t:"\t",n:``\n``,v:"\v",f:"\f",r:"\r",'"':'"',"\\":"\\"};function Ct(i){return i.length>=2&&i.startsWith('"` &&
             `')&&i.endsWith('"')}function ge(i){return Ct(i)?i.slice(1,-1).replace(/(?:\\[0-3][0-7]{2})+|\\([abtnvfr"\\])/g,(n,t)=>{if(t!==void 0)return Yt[t];let e=n.replace(/\\([0-3][0-7]{2})/g,(r,l)=>``%${parse` &&
             `Int(l,8).toString(16).padStart(2,"0")}``);try{return decodeURIComponent(e)}catch{return n}}):i}var xt=["a/","b/","i/","w/","c/","o/"];function Z(i,n){let t=n!==void 0?[...xt,n]:xt,e=ge(i),r=t.find(l=>` &&
             `e.startsWith(l));return r?e.slice(r.length):e}function yt(i,n,t){let e=i.slice(4);if(e.endsWith("\t"))e=e.slice(0,-1);else if(!n&&!Ct(e)){let r=e.indexOf("\t");r!==-1&&(e=e.slice(0,r)),e=e.replace(/\s` &&
             `+\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}(?:\.\d+)? [+-]\d{4}.*$/,"")}return Z(e,t)}function Ae(i,n={}){let t=[],e=null,r=null,l=null,s=null,o=null,a=null,f=null,h=null,v=null,d="--- ",c="+++ ",m="@@",b=/^` &&
             `old mode (\d{6})/,w=/^new mode (\d{6})/,P=/^deleted file mode (\d{6})/,g=/^new file mode (\d{6})/,C=/^copy from (.+)/,T=/^copy to (.+)/,E=/^rename from (.+)/,V=/^rename to (.+)/,u=/^similarity index (` &&
             `\d+)%/,p=/^dissimilarity index (\d+)%/,x=/^index ([\da-z]+)\.\.([\da-z]+)\s*(\d{6})?/,S=/^GIT binary patch/,U=/^index ([\da-z]+),([\da-z]+)\.\.([\da-z]+)/,_=/^mode (\d{6}),(\d{6})\.\.(\d{6})/,te=/^new` &&
             ` file mode (\d{6})/,D=/^deleted file mode (\d{6}),(\d{6})/,Q=qt(i),A=Q.map(y=>y.replace(Xt,"")),G=wt.test(A[0]),W=!1;function X(){r!==null&&e!==null&&(e.blocks.push(r),r=null)}function H(){e!==null&&(` &&
             `!e.oldName&&h!==null&&(e.oldName=h),!e.newName&&v!==null&&(e.newName=v),e.newName&&(t.push(e),e=null)),h=null,v=null}function ne(){X(),H(),e={blocks:[],deletedLines:0,addedLines:0}}function z(y){X();l`.
    result = result &&
             `et L;e!==null&&(a=null,f=null,(L=/^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@.*/.exec(y))?(e.isCombined=!1,l=parseInt(L[1],10),o=parseInt(L[3],10),G&&(a=L[2]===void 0?1:parseInt(L[2],10),f=L[4]===void` &&
             ` 0?1:parseInt(L[4],10))):(L=/^@@@ -(\d+)(?:,\d+)? -(\d+)(?:,\d+)? \+(\d+)(?:,\d+)? @@@.*/.exec(y))?(e.isCombined=!0,l=parseInt(L[1],10),s=parseInt(L[2],10),o=parseInt(L[3],10)):(y.startsWith(m)&&conso` &&
             `le.error("Failed to parse lines, starting in 0!"),l=0,o=0,e.isCombined=!1)),r={lines:[],oldStartLine:l,oldStartLine2:s,newStartLine:o,header:y}}function q(y){if(e===null||r===null||l===null||o===null)` &&
             `return;let L={content:y},N=e.isCombined?["+ "," +","++"]:["+"],j=e.isCombined?["- "," -","--"]:["-"],k=bt(y,N),R=!k&&bt(y,j);a!==null&&f!==null&&(k||a--,R||f--),k?(e.addedLines++,L.type=F.INSERT,L.old` &&
             `Number=void 0,L.newNumber=o++):R?(e.deletedLines++,L.type=F.DELETE,L.oldNumber=l++,L.newNumber=void 0):(L.type=F.CONTEXT,L.oldNumber=l++,L.newNumber=o++),r.lines.push(L)}function ie(y){let L=y+1;for(;` &&
             `L<A.length-3;){if(vt(A[L]))return!1;if(A[L].startsWith(d)&&A[L+1].startsWith(c)&&A[L+2].startsWith(m))return!0;L++}return!1}return A.forEach((y,L)=>{if(G&&wt.test(y)){X(),H(),W=!1;return}if(W)return;i` &&
             `f(G&&y==="-- "&&e?.isGitDiff&&(!r||a===0&&f===0)){W=!0;return}if(y.startsWith("\\ ")){let B=r?.lines,re=B?.[B.length-1];re&&re.content===Q[L-1]&&(re.noNewline=y);return}if(!y||y.startsWith("*"))return` &&
             `;let N,j=A[L-1],k=A[L+1],R=A[L+2];if(vt(y)){if(ne(),(N=zt.exec(y))&&(h=Z(N[1],n.srcPrefix),v=Z(N[2],n.dstPrefix)),e===null)throw new Error("Where is my file !!!");e.isGitDiff=!0;return}if(y.startsWith` &&
             `("Binary files")&&!e?.isGitDiff){if(ne(),(N=Gt.exec(y))?(h=Z(N[1],n.srcPrefix),v=Z(N[2],n.dstPrefix)):(N=Jt(y))&&(h=Z(N[0],n.srcPrefix),v=Z(N[1],n.dstPrefix)),e===null)throw new Error("Where is my fil` &&
             `e !!!");e.isBinary=!0,z("Binary file");return}if((!e||!e.isGitDiff&&e&&y.startsWith(d)&&k.startsWith(c)&&R.startsWith(m))&&ne(),!e?.isTooBig){if(e&&(typeof n.diffMaxChanges=="number"&&e.addedLines+e.d` &&
             `eletedLines>n.diffMaxChanges||typeof n.diffMaxLineLength=="number"&&y.length>n.diffMaxLineLength)){e.isTooBig=!0,e.addedLines=0,e.deletedLines=0,e.blocks=[],r=null;let B=typeof n.diffTooBigMessage=="f` &&
             `unction"?n.diffTooBigMessage(t.length):"Diff too big to be displayed";z(B);return}if(y.startsWith(d)&&k.startsWith(c)||y.startsWith(c)&&j.startsWith(d)){if(e&&!e.oldName&&y.startsWith("--- ")&&(N=yt(y` &&
             `,e.isGitDiff,n.srcPrefix))){e.oldName=N,e.language=mt(e.oldName,e.language);return}if(e&&!e.newName&&y.startsWith("+++ ")&&(N=yt(y,e.isGitDiff,n.dstPrefix))){e.newName=N,e.language=mt(e.newName,e.lang` &&
             `uage);return}}if(e&&(y.startsWith(m)||e.isGitDiff&&e.oldName&&e.newName&&!r)){z(y);return}if(r&&(y.startsWith("+")||y.startsWith("-")||y.startsWith(" "))){q(Q[L]);return}if(e===null)throw new Error("W` &&
             `here is my file !!!");(N=b.exec(y))?e.oldMode=N[1]:(N=w.exec(y))?e.newMode=N[1]:(N=P.exec(y))?(e.deletedFileMode=N[1],e.isDeleted=!0):(N=g.exec(y))?(e.newFileMode=N[1],e.isNew=!0):(N=C.exec(y))?(ie(L)` &&
             `||(e.oldName=ge(N[1])),e.isCopy=!0):(N=T.exec(y))?(ie(L)||(e.newName=ge(N[1])),e.isCopy=!0):(N=E.exec(y))?(ie(L)||(e.oldName=ge(N[1])),e.isRename=!0):(N=V.exec(y))?(ie(L)||(e.newName=ge(N[1])),e.isRen` &&
             `ame=!0):(N=Vt.exec(y))?(e.isBinary=!0,e.oldName=Z(N[1],n.srcPrefix),e.newName=Z(N[2],n.dstPrefix),z("Binary file")):S.test(y)?(e.isBinary=!0,z(y)):(N=u.exec(y))?e.unchangedPercentage=parseInt(N[1],10)` &&
             `:(N=p.exec(y))?e.changedPercentage=parseInt(N[1],10):(N=x.exec(y))?(e.checksumBefore=N[1],e.checksumAfter=N[2],N[3]&&(e.mode=N[3])):(N=U.exec(y))?(e.checksumBefore=[N[2],N[3]],e.checksumAfter=N[1]):(N` &&
             `=_.exec(y))?(e.oldMode=[N[2],N[3]],e.newMode=N[1]):(N=te.exec(y))?(e.newFileMode=N[1],e.isNew=!0):(N=D.exec(y))&&(e.deletedFileMode=N[1],e.isDeleted=!0)}}),X(),H(),t}var J=class{diff(n,t,e={}){let r;t` &&
             `ypeof e=="function"?(r=e,e={}):"callback"in e&&(r=e.callback);let l=this.castInput(n,e),s=this.castInput(t,e),o=this.removeEmpty(this.tokenize(l,e)),a=this.removeEmpty(this.tokenize(s,e));return this.` &&
             `diffWithOptionsObj(o,a,e,r)}diffWithOptionsObj(n,t,e,r){var l;let s=g=>{if(g=this.postProcess(g,e),r){setTimeout(function(){r(g)},0);return}else return g},o=t.length,a=n.length,f=1,h=o+a;e.maxEditLeng` &&
             `th!=null&&(h=Math.min(h,e.maxEditLength));let v=(l=e.timeout)!==null&&l!==void 0?l:1/0,d=Date.now()+v,c=[{oldPos:-1,lastComponent:void 0}],m=this.extractCommon(c[0],t,n,0,e);if(c[0].oldPos+1>=a&&m+1>=` &&
             `o)return s(this.buildValues(c[0].lastComponent,t,n));let b=-1/0,w=1/0,P=()=>{for(let g=Math.max(b,-f);g<=Math.min(w,f);g+=2){let C,T=c[g-1],E=c[g+1];T&&(c[g-1]=void 0);let V=!1;if(E){let p=E.oldPos-g;` &&
             `V=E&&0<=p&&p<o}let u=T&&T.oldPos+1<a;if(!V&&!u){c[g]=void 0;continue}if(!u||V&&T.oldPos<E.oldPos?C=this.addToPath(E,!0,!1,0,e):C=this.addToPath(T,!1,!0,1,e),m=this.extractCommon(C,t,n,g,e),C.oldPos+1>` &&
             `=a&&m+1>=o)return s(this.buildValues(C.lastComponent,t,n))||!0;c[g]=C,C.oldPos+1>=a&&(w=Math.min(w,g-1)),m+1>=o&&(b=Math.max(b,g+1))}f++};if(r)(function g(){setTimeout(function(){if(f>h||Date.now()>d)` &&
             `return r(void 0);P()||g()},0)})();else for(;f<=h&&Date.now()<=d;){let g=P();if(g)return g}}addToPath(n,t,e,r,l){let s=n.lastComponent;return s&&!l.oneChangePerToken&&s.added===t&&s.removed===e?{oldPos` &&
             `:n.oldPos+r,lastComponent:{count:s.count+1,added:t,removed:e,previousComponent:s.previousComponent}}:{oldPos:n.oldPos+r,lastComponent:{count:1,added:t,removed:e,previousComponent:s}}}extractCommon(n,t` &&
             `,e,r,l){let s=t.length,o=e.length,a=n.oldPos,f=a-r,h=0;for(;f+1<s&&a+1<o&&this.equals(e[a+1],t[f+1],l);)f++,a++,h++,l.oneChangePerToken&&(n.lastComponent={count:1,previousComponent:n.lastComponent,add` &&
             `ed:!1,removed:!1});return h&&!l.oneChangePerToken&&(n.lastComponent={count:h,previousComponent:n.lastComponent,added:!1,removed:!1}),n.oldPos=a,f}equals(n,t,e){return e.comparator?e.comparator(n,t):n=` &&
             `==t||!!e.ignoreCase&&n.toLowerCase()===t.toLowerCase()}removeEmpty(n){let t=[];for(let e=0;e<n.length;e++)n[e]&&t.push(n[e]);return t}castInput(n,t){return n}tokenize(n,t){return Array.from(n)}join(n)` &&
             `{return n.join("")}postProcess(n,t){return n}get useLongestToken(){return!1}buildValues(n,t,e){let r=[],l;for(;n;)r.push(n),l=n.previousComponent,delete n.previousComponent,n=l;r.reverse();let s=r.len` &&
             `gth,o=0,a=0,f=0;for(;o<s;o++){let h=r[o];if(h.removed)h.value=this.join(e.slice(f,f+h.count)),f+=h.count;else{if(!h.added&&this.useLongestToken){let v=t.slice(a,a+h.count);v=v.map(function(d,c){let m=` &&
             `e[f+c];return m.length>d.length?m:d}),h.value=this.join(v)}else h.value=this.join(t.slice(a,a+h.count));a+=h.count,h.added||(f+=h.count)}}return r}};var Re=class extends J{},Tt=new Re;function je(i,n,` &&
             `t){return Tt.diff(i,n,t)}function Be(i,n){let t;for(t=0;t<i.length&&t<n.length;t++)if(i[t]!=n[t])return i.slice(0,t);return i.slice(0,t)}function $e(i,n){let t;if(!i||!n||i[i.length-1]!=n[n.length-1])` &&
             `return"";for(t=0;t<i.length&&t<n.length;t++)if(i[i.length-(t+1)]!=n[n.length-(t+1)])return i.slice(-t);return i.slice(-t)}function Ee(i,n,t){if(i.slice(0,n.length)!=n)throw Error(``string ${JSON.strin` &&
             `gify(i)} doesn't start with prefix ${JSON.stringify(n)}; this is a bug``);return t+i.slice(n.length)}function Pe(i,n,t){if(!n)return i+t;if(i.slice(-n.length)!=n)throw Error(``string ${JSON.stringify(` &&
             `i)} doesn't end with suffix ${JSON.stringify(n)}; this is a bug``);return i.slice(0,-n.length)+t}function fe(i,n){return Ee(i,n,"")}function ve(i,n){return Pe(i,n,"")}function _e(i,n){return n.slice(0` &&
             `,Zt(i,n))}function Zt(i,n){let t=0;i.length>n.length&&(t=i.length-n.length);let e=n.length;i.length<n.length&&(e=i.length);let r=Array(e),l=0;r[0]=0;for(let s=1;s<e;s++){for(n[s]==n[l]?r[s]=r[l]:r[s]=` &&
             `l;l>0&&n[s]!=n[l];)l=r[l];n[s]==n[l]&&l++}l=0;for(let s=t;s<i.length;s++){for(;l>0&&i[s]!=n[l];)l=r[l];i[s]==n[l]&&l++}return l}function ze(i,n){let t=[];for(let e of Array.from(n.segment(i))){let r=e` &&
             `.segment;t.length&&/\s/.test(t[t.length-1])&&/\s/.test(r)?t[t.length-1]+=r:t.push(r)}return t}function De(i,n){if(n)return de(i,n)[1];let t;for(t=i.length-1;t>=0&&i[t].match(/\s/);t--);return i.substr` &&
             `ing(t+1)}function le(i,n){if(n)return de(i,n)[0];let t=i.match(/^\s*/);return t?t[0]:""}function de(i,n){if(!n)return[le(i),De(i)];if(n.resolvedOptions().granularity!="word")throw new Error('The segme` &&
             `nter passed must have a granularity of "word"');let t=ze(i,n),e=t[0],r=t[t.length-1],l=/\s/.test(e)?e:"",s=/\s/.test(r)?r:"";return[l,s]}var Fe="a-zA-Z0-9_\\u{AD}\\u{C0}-\\u{D6}\\u{D8}-\\u{F6}\\u{F8}-` &&
             `\\u{2C6}\\u{2C8}-\\u{2D7}\\u{2DE}-\\u{2FF}\\u{1E00}-\\u{1EFF}",Kt=new RegExp(``[${Fe}]+|\\s+|[^${Fe}]``,"ug"),Ge=class extends J{equals(n,t,e){return e.ignoreCase&&(n=n.toLowerCase(),t=t.toLowerCase()` &&
             `),n.trim()===t.trim()}tokenize(n,t={}){let e;if(t.intlSegmenter){let s=t.intlSegmenter;if(s.resolvedOptions().granularity!="word")throw new Error('The segmenter passed must have a granularity of "word` &&
             `"');e=ze(n,s)}else e=n.match(Kt)||[];let r=[],l=null;return e.forEach(s=>{/\s/.test(s)?l==null?r.push(s):r.push(r.pop()+s):l!=null&&/\s/.test(l)?r[r.length-1]==l?r.push(r.pop()+s):r.push(l+s):r.push(s` &&
             `),l=s}),r}join(n){return n.map((t,e)=>e==0?t:t.replace(/^\s+/,"")).join("")}postProcess(n,t){if(!n||t.oneChangePerToken)return n;let e=null,r=null,l=null;return n.forEach(s=>{s.added?r=s:s.removed?l=s` &&
             `:((r||l)&&St(e,l,r,s,t.intlSegmenter),e=s,r=null,l=null)}),(r||l)&&St(e,l,r,null,t.intlSegmenter),n}},en=new Ge;function St(i,n,t,e,r){if(n&&t){let[l,s]=de(n.value,r),[o,a]=de(t.value,r);if(i){let f=B` &&
             `e(l,o);i.value=Pe(i.value,o,f),n.value=fe(n.value,f),t.value=fe(t.value,f)}if(e){let f=$e(s,a);e.value=Ee(e.value,a,f),n.value=ve(n.value,f),t.value=ve(t.value,f)}}else if(t){if(i){let l=le(t.value,r)` &&
             `;t.value=t.value.substring(l.length)}if(e){let l=le(e.value,r);e.value=e.value.substring(l.length)}}else if(i&&e){let l=le(e.value,r),[s,o]=de(n.value,r),a=Be(l,s);n.value=fe(n.value,a);let f=$e(fe(l,` &&
             `a),o);n.value=ve(n.value,f),e.value=Ee(e.value,l,f),i.value=Pe(i.value,l,l.slice(0,l.length-f.length))}else if(e){let l=le(e.value,r),s=De(n.value,r),o=_e(s,l);n.value=ve(n.value,o)}else if(i){let l=D` &&
             `e(i.value,r),s=le(n.value,r),o=_e(l,s);n.value=fe(n.value,o)}}var Ve=class extends J{tokenize(n){let t=new RegExp(``(\\r?\\n)|[${Fe}]+|[^\\S\\n\\r]+|[^${Fe}]``,"ug");return n.match(t)||[]}},Lt=new Ve;` &&
             `function Xe(i,n,t){return Lt.diff(i,n,t)}var qe=class extends J{constructor(){super(...arguments),this.tokenize=nn}equals(n,t,e){return e.ignoreWhitespace?((!e.newlineIsToken||!n.includes(``\n``))&&(n` &&
             `=n.trim()),(!e.newlineIsToken||!t.includes(``\n``))&&(t=t.trim())):e.ignoreNewlineAtEof&&!e.newlineIsToken&&(n.endsWith(``\n``)&&(n=n.slice(0,-1)),t.endsWith(``\n``)&&(t=t.slice(0,-1))),super.equals(n` &&
             `,t,e)}},tn=new qe;function Je(i,n,t){return tn.diff(i,n,t)}function nn(i,n){n.stripTrailingCr&&(i=i.replace(/\r\n/g,``\n``));let t=[],e=i.split(/(\n|\r\n)/);e[e.length-1]||e.pop();for(let r=0;r<e.leng` &&
             `th;r++){let l=e[r];r%2&&!n.newlineIsToken?t[t.length-1]+=l:t.push(l)}return t}function rn(i){for(let n=0;n<i.length;n++)if(i[n]<" "||i[n]>"~"||i[n]==='"'||i[n]==="\\")return!0;return!1}function K(i){i` &&
             `f(!rn(i))return i;let n='"',t=(new TextEncoder).encode(i),e=0;for(;e<t.length;){let r=t[e];r===7?n+="\\a":r===8?n+="\\b":r===9?n+="\\t":r===10?n+="\\n":r===11?n+="\\v":r===12?n+="\\f":r===13?n+="\\r":` &&
             `r===34?n+='\\"':r===92?n+="\\\\":r>=32&&r<=126?n+=String.fromCharCode(r):n+="\\"+r.toString(8).padStart(3,"0"),e++}return n+='"',n}var Ye={includeIndex:!0,includeUnderline:!0,includeFileHeaders:!0};fu` &&
             `nction Qe(i,n,t,e,r,l,s){let o;s?typeof s=="function"?o={callback:s}:o=s:o={},typeof o.context>"u"&&(o.context=4);let a=o.context;if(o.newlineIsToken)throw new Error("newlineIsToken may not be used wi` &&
             `th patch-generation functions, only with diffing functions");if(o.callback){let{callback:h}=o;Je(t,e,Object.assign(Object.assign({},o),{callback:v=>{let d=f(v);h(d)}}))}else return f(Je(t,e,o));functi` &&
             `on f(h){if(!h)return;h.push({value:"",lines:[]});function v(g){return g.map(function(C){return" "+C})}let d=[],c=0,m=0,b=[],w=1,P=1;for(let g=0;g<h.length;g++){let C=h[g],T=C.lines||sn(C.value);if(C.l` &&
             `ines=T,C.added||C.removed){if(!c){let E=h[g-1];c=w,m=P,E&&(b=a>0?v(E.lines.slice(-a)):[],c-=b.length,m-=b.length)}for(let E of T)b.push((C.added?"+":"-")+E);C.added?P+=T.length:w+=T.length}else{if(c)i` &&
             `f(T.length<=a*2&&g<h.length-2)for(let E of v(T))b.push(E);else{let E=Math.min(T.length,a);for(let u of v(T.slice(0,E)))b.push(u);let V={oldStart:c,oldLines:w-c+E,newStart:m,newLines:P-m+E,lines:b};d.p` &&
             `ush(V),c=0,m=0,b=[]}w+=T.length,P+=T.length}}for(let g of d)for(let C=0;C<g.lines.length;C++)g.lines[C].endsWith(``\n``)?g.lines[C]=g.lines[C].slice(0,-1):(g.lines.splice(C+1,0,"\\ No newline at end o` &&
             `f file"),C++);return{oldFileName:i,newFileName:n,oldHeader:r,newHeader:l,hunks:d}}}function Ie(i,n){var t,e,r,l,s,o;if(n||(n=Ye),Array.isArray(i)){if(i.length>1&&!n.includeFileHeaders&&!i.every(h=>h.i` &&
             `sGit))throw new Error("Cannot omit file headers on a multi-file patch. (The result would be unparseable; how would a tool trying to apply the patch know which changes are to which file?)");return i.ma` &&
             `p(h=>Ie(h,n)).join(``\n``)}let a=[];if(i.isGit){if(n=Ye,!i.oldFileName)throw new Error("oldFileName must be specified for Git patches");if(!i.newFileName)throw new Error("newFileName must be specified` &&
             ` for Git patches");let h=i.oldFileName,v=i.newFileName;i.isCreate&&h==="/dev/null"?h=v.replace(/^b\//,"a/"):i.isDelete&&v==="/dev/null"&&(v=h.replace(/^a\//,"b/")),a.push("diff --git "+K(h)+" "+K(v)),` &&
             `i.isDelete&&a.push("deleted file mode "+((t=i.oldMode)!==null&&t!==void 0?t:"100644")),i.isCreate&&a.push("new file mode "+((e=i.newMode)!==null&&e!==void 0?e:"100644")),i.oldMode&&i.newMode&&!i.isDel` &&
             `ete&&!i.isCreate&&(a.push("old mode "+i.oldMode),a.push("new mode "+i.newMode)),i.isRename&&(a.push("rename from "+K(((r=i.oldFileName)!==null&&r!==void 0?r:"").replace(/^a\//,""))),a.push("rename to ` &&
             `"+K(((l=i.newFileName)!==null&&l!==void 0?l:"").replace(/^b\//,"")))),i.isCopy&&(a.push("copy from "+K(((s=i.oldFileName)!==null&&s!==void 0?s:"").replace(/^a\//,""))),a.push("copy to "+K(((o=i.newFil` &&
             `eName)!==null&&o!==void 0?o:"").replace(/^b\//,""))))}else n.includeIndex&&i.oldFileName==i.newFileName&&i.oldFileName!==void 0&&a.push("Index: "+i.oldFileName),n.includeUnderline&&a.push("===========` &&
             `========================================================");let f=i.hunks.length>0;n.includeFileHeaders&&i.oldFileName!==void 0&&i.newFileName!==void 0&&(!i.isGit||f)&&(a.push("--- "+K(i.oldFileName)+(` &&
             `i.oldHeader?"\t"+i.oldHeader:"")),a.push("+++ "+K(i.newFileName)+(i.newHeader?"\t"+i.newHeader:"")));for(let h=0;h<i.hunks.length;h++){let v=i.hunks[h],d=v.oldLines===0?v.oldStart-1:v.oldStart,c=v.new` &&
             `Lines===0?v.newStart-1:v.newStart;a.push("@@ -"+d+","+v.oldLines+" +"+c+","+v.newLines+" @@");for(let m of v.lines)a.push(m)}return a.join(``\n``)+``\n``}function Ze(i,n,t,e,r,l,s){if(typeof s=="funct` &&
             `ion"&&(s={callback:s}),s?.callback){let{callback:o}=s;Qe(i,n,t,e,r,l,Object.assign(Object.assign({},s),{callback:a=>{o(a?Ie(a,s.headerOptions):void 0)}}))}else{let o=Qe(i,n,t,e,r,l,s);return o?Ie(o,s?` &&
             `.headerOptions):void 0}}function sn(i){let n=i.endsWith(``\n``),t=i.split(``\n``).map(e=>e+``\n``);return n?t.pop():t.push(t.pop().slice(0,-1)),t}var an=["-","[","]","/","{","}","(",")","*","+","?",".` &&
             `","\\","^","$","|"],Vn=RegExp("["+an.join("\\")+"]","g");function Ke(i){return i&&i.replace(/\\/g,"/")}function Et(i){let n,t,e,r=0;for(n=0,e=i.length;n<e;n++)t=i.charCodeAt(n),r=(r<<5)-r+t,r|=0;retur` &&
             `n r}function He(i){let n=i.length,t=-1/0;for(let e=0;e<n;e++)t=Math.max(t,i[e]);return t}function on(i,n){if(i.length===0)return n.length;if(n.length===0)return i.length;let t=[],e;for(e=0;e<=n.length` &&
             `;e++)t[e]=[e];let r;for(r=0;r<=i.length;r++)t[0][r]=r;for(e=1;e<=n.length;e++)for(r=1;r<=i.length;r++)n.charAt(e-1)===i.charAt(r-1)?t[e][r]=t[e-1][r-1]:t[e][r]=Math.min(t[e-1][r-1]+1,Math.min(t[e][r-1`.
    result = result &&
             `]+1,t[e-1][r]+1));return t[n.length][i.length]}function ce(i){return(n,t)=>{let e=i(n).trim(),r=i(t).trim();return on(e,r)/(e.length+r.length)}}function ue(i){function n(e,r,l=new Map){let s=1/0,o;for` &&
             `(let a=0;a<e.length;++a)for(let f=0;f<r.length;++f){let h=JSON.stringify([e[a],r[f]]),v;l.has(h)&&(v=l.get(h))||(v=i(e[a],r[f]),l.set(h,v)),v<s&&(s=v,o={indexA:a,indexB:f,score:s})}return o}function t` &&
             `(e,r,l=0,s=new Map){let o=n(e,r,s);if(!o||e.length+r.length<3)return[[e,r]];let a=e.slice(0,o.indexA),f=r.slice(0,o.indexB),h=[e[o.indexA]],v=[r[o.indexB]],d=o.indexA+1,c=o.indexB+1,m=e.slice(d),b=r.s` &&
             `lice(c),w=t(a,f,l+1,s),P=t(h,v,l+1,s),g=t(m,b,l+1,s),C=P;return(o.indexA>0||o.indexB>0)&&(C=w.concat(C)),(e.length>d||r.length>c)&&(C=C.concat(g)),C}return t}var M={INSERTS:"d2h-ins",DELETES:"d2h-del"` &&
             `,CONTEXT:"d2h-cntx",INFO:"d2h-info",INSERT_CHANGES:"d2h-ins d2h-change",DELETE_CHANGES:"d2h-del d2h-change"},ae={matching:ht.NONE,matchWordsThreshold:.25,maxLineLengthHighlight:1e4,diffStyle:pt.WORD,c` &&
             `olorScheme:se.LIGHT,wrapLines:!1,showInvisibles:!1},Y="/",Pt=ce(i=>i.value),fn=ue(Pt);function tt(i){return i.indexOf("dev/null")!==-1}function dn(i){return i.replace(/(<ins[^>]*>((.|\n)*?)<\/ins>)/g,` &&
             `"")}function cn(i){return i.replace(/(<del[^>]*>((.|\n)*?)<\/del>)/g,"")}function he(i){switch(i){case F.CONTEXT:return M.CONTEXT;case F.INSERT:return M.INSERTS;case F.DELETE:return M.DELETES}}functio` &&
             `n pe(i){switch(i){case se.DARK:return"d2h-dark-color-scheme";case se.AUTO:return"d2h-auto-color-scheme";case se.LIGHT:default:return"d2h-light-color-scheme"}}function un(i){return i?2:1}function ee(i)` &&
             `{return i.slice(0).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;").replace(/'/g,"&#x27;").replace(/\//g,"&#x2F;")}var hn=/[\u0000-\u0008\u000a-\u001f\u007f]/g,pn` &&
             `=9216,mn="\u2421";function bn(i){return i.replace(hn,n=>{let t=n.charCodeAt(0);return``<span class="d2h-invisible">${t===127?mn:String.fromCharCode(pn+t)}</span>``})}function Oe(i,n){return n?bn(i):i.` &&
             `replace(/\r/g,"")}function we(i){return Object.assign(Object.assign({},$(i,!1)),{type:M.CONTEXT})}function $(i,n,t=!0){let e=un(n);return{prefix:i.substring(0,e),content:t?ee(i.substring(e)):i.substri` &&
             `ng(e)}}function oe(i){let n=Ke(i.oldName),t=Ke(i.newName);if(n!==t&&!tt(n)&&!tt(t)){let e=[],r=[],l=n.split(Y),s=t.split(Y),o=l.length,a=s.length,f=0,h=o-1,v=a-1;for(;f<h&&f<v&&l[f]===s[f];)e.push(s[f` &&
             `]),f+=1;for(;h>f&&v>f&&l[h]===s[v];)r.unshift(s[v]),h-=1,v-=1;let d=e.join(Y),c=r.join(Y),m=l.slice(f,h+1).join(Y),b=s.slice(f,v+1).join(Y);return d.length&&c.length?d+Y+"{"+m+" \u2192 "+b+"}"+Y+c:d.l` &&
             `ength?d+Y+"{"+m+" \u2192 "+b+"}":c.length?"{"+m+" \u2192 "+b+"}"+Y+c:n+" \u2192 "+t}else return tt(t)?n:t}function me(i){return``d2h-${Et(oe(i)).toString().slice(-6)}``}function be(i){let n="file-chan` &&
             `ged";return i.isRename||i.isCopy?n="file-renamed":i.isNew?n="file-added":i.isDeleted?n="file-deleted":i.newName!==i.oldName&&(n="file-renamed"),n}function We(i,n,t,e={}){let{matching:r,maxLineLengthHi` &&
             `ghlight:l,matchWordsThreshold:s,diffStyle:o}=Object.assign(Object.assign({},ae),e),a=$(i,t,!1),f=$(n,t,!1);if(a.content.length>l||f.content.length>l)return{oldLine:{prefix:a.prefix,content:ee(a.conten` &&
             `t)},newLine:{prefix:f.prefix,content:ee(f.content)}};let h=o==="char"?je(a.content,f.content):Xe(a.content,f.content),v=[];if(o==="word"&&r==="words"){let c=h.filter(w=>w.removed),m=h.filter(w=>w.adde` &&
             `d);fn(m,c).forEach(w=>{w[0].length===1&&w[1].length===1&&Pt(w[0][0],w[1][0])<s&&(v.push(w[0][0]),v.push(w[1][0]))})}let d=h.reduce((c,m)=>{let b=m.added?"ins":m.removed?"del":null,w=v.indexOf(m)>-1?' ` &&
             `class="d2h-change"':"",P=ee(m.value);return b!==null?``${c}<${b}${w}>${P}</${b}>``:``${c}${P}``},"");return{oldLine:{prefix:a.prefix,content:dn(d)},newLine:{prefix:f.prefix,content:cn(d)}}}var Dt="fil` &&
             `e-summary",gn="icon",vn={colorScheme:ae.colorScheme},Ue=class{constructor(n,t={}){this.hoganUtils=n,this.config=Object.assign(Object.assign({},vn),t)}render(n){let t=n.map(e=>this.hoganUtils.render(Dt` &&
             `,"line",{fileHtmlId:me(e),oldName:e.oldName,newName:e.newName,fileName:oe(e),deletedLines:"-"+e.deletedLines,addedLines:"+"+e.addedLines},{fileIcon:this.hoganUtils.template(gn,be(e))})).join(``\n``);r` &&
             `eturn this.hoganUtils.render(Dt,"wrapper",{colorScheme:pe(this.config.colorScheme),filesNumber:n.length,files:t})}};var it=Object.assign(Object.assign({},ae),{renderNothingWhenEmpty:!1,matchingMaxComp` &&
             `arisons:2500,maxLineSizeInBlockForComparison:200}),xe="generic",Ft="line-by-line",wn="icon",xn="tag",ye=class{constructor(n,t={}){this.hoganUtils=n,this.config=Object.assign(Object.assign({},it),t)}re` &&
             `nder(n){let t=n.map(e=>{let r;return e.blocks.length?r=this.generateFileHtml(e):r=this.generateEmptyDiff(),this.makeFileDiffHtml(e,r)}).join(``\n``);return this.hoganUtils.render(xe,"wrapper",{colorSc` &&
             `heme:pe(this.config.colorScheme),content:t})}makeFileDiffHtml(n,t){if(this.config.renderNothingWhenEmpty&&Array.isArray(n.blocks)&&n.blocks.length===0)return"";let e=this.hoganUtils.template(Ft,"file-` &&
             `diff"),r=this.hoganUtils.template(xe,"file-path"),l=this.hoganUtils.template(wn,"file"),s=this.hoganUtils.template(xn,be(n));return e.render(Object.assign(Object.assign({file:n,fileHtmlId:me(n),diffs:` &&
             `t},this.config.wrapLines===!0?{wrapLines:!0}:{}),{filePath:r.render({fileDiffName:oe(n)},{fileIcon:l,fileTag:s})}))}generateEmptyDiff(){return this.hoganUtils.render(xe,"empty-diff",{contentClass:"d2h` &&
             `-code-line",CSSLineClass:M})}generateFileHtml(n){let t=ue(ce(e=>$(e.content,n.isCombined).content));return n.blocks.map(e=>{let r=this.hoganUtils.render(xe,"block-header",{CSSLineClass:M,blockHeader:n` &&
             `.isTooBig?e.header:ee(e.header),lineClass:"d2h-code-linenumber",contentClass:"d2h-code-line"});return this.applyLineGroupping(e).forEach(([l,s,o])=>{if(s.length&&o.length&&!l.length)this.applyRematchM` &&
             `atching(s,o,t).map(([a,f])=>{let{left:h,right:v}=this.processChangedLines(n,n.isCombined,a,f);r+=h,r+=v});else if(l.length)l.forEach(a=>{let{prefix:f,content:h}=$(a.content,n.isCombined);r+=this.gener` &&
             `ateSingleLineHtml(n,{type:M.CONTEXT,prefix:f,content:h,oldNumber:a.oldNumber,newNumber:a.newNumber}),r+=this.generateNoNewlineHtml(n,a.noNewline)});else if(s.length||o.length){let{left:a,right:f}=this` &&
             `.processChangedLines(n,n.isCombined,s,o);r+=a,r+=f}else console.error("Unknown state reached while processing groups of lines",l,s,o)}),r}).join(``\n``)}applyLineGroupping(n){let t=[],e=[],r=[];for(le` &&
             `t l=0;l<n.lines.length;l++){let s=n.lines[l];(s.type!==F.INSERT&&r.length||s.type===F.CONTEXT&&e.length>0)&&(t.push([[],e,r]),e=[],r=[]),s.type===F.CONTEXT?t.push([[s],[],[]]):s.type===F.INSERT&&e.len` &&
             `gth===0?t.push([[],[],[s]]):s.type===F.INSERT&&e.length>0?r.push(s):s.type===F.DELETE&&e.push(s)}return(e.length||r.length)&&t.push([[],e,r]),t}applyRematchMatching(n,t,e){let r=n.length*t.length,l=He` &&
             `(n.concat(t).map(o=>o.content.length));return r<this.config.matchingMaxComparisons&&l<this.config.maxLineSizeInBlockForComparison&&(this.config.matching==="lines"||this.config.matching==="words")?e(n,` &&
             `t):[[n,t]]}processChangedLines(n,t,e,r){let l={right:"",left:""},s=Math.max(e.length,r.length);for(let o=0;o<s;o++){let a=e[o],f=r[o],h=a!==void 0&&f!==void 0?We(a.content,f.content,t,this.config):voi` &&
             `d 0,v=a!==void 0&&a.oldNumber!==void 0?Object.assign(Object.assign({},h!==void 0?{prefix:h.oldLine.prefix,content:h.oldLine.content,type:M.DELETE_CHANGES}:Object.assign(Object.assign({},$(a.content,t)` &&
             `),{type:he(a.type)})),{oldNumber:a.oldNumber,newNumber:a.newNumber}):void 0,d=f!==void 0&&f.newNumber!==void 0?Object.assign(Object.assign({},h!==void 0?{prefix:h.newLine.prefix,content:h.newLine.cont` &&
             `ent,type:M.INSERT_CHANGES}:Object.assign(Object.assign({},$(f.content,t)),{type:he(f.type)})),{oldNumber:f.oldNumber,newNumber:f.newNumber}):void 0,{left:c,right:m}=this.generateLineHtml(n,v,d);l.left` &&
             `+=c+this.generateNoNewlineHtml(n,a?.noNewline),l.right+=m+this.generateNoNewlineHtml(n,f?.noNewline)}return l}generateNoNewlineHtml(n,t){return t===void 0?"":this.generateSingleLineHtml(n,we(t))}gener` &&
             `ateLineHtml(n,t,e){return{left:this.generateSingleLineHtml(n,t),right:this.generateSingleLineHtml(n,e)}}generateSingleLineHtml(n,t){if(t===void 0)return"";let e=this.hoganUtils.render(Ft,"numbers",{ol` &&
             `dNumber:t.oldNumber||"",newNumber:t.newNumber||""});return this.hoganUtils.render(xe,"line",{type:t.type,lineClass:"d2h-code-linenumber",contentClass:"d2h-code-line",prefix:t.prefix===" "?"&nbsp;":t.p` &&
             `refix,content:Oe(t.content,this.config.showInvisibles),lineNumber:e,line:t,file:n})}};var st=Object.assign(Object.assign({},ae),{renderNothingWhenEmpty:!1,matchingMaxComparisons:2500,maxLineSizeInBloc` &&
             `kForComparison:200}),Ne="generic",rt="side-by-side",yn="icon",Nn="tag",Ce=class{constructor(n,t={}){this.hoganUtils=n,this.config=Object.assign(Object.assign({},st),t)}render(n){let t=n.map(e=>{let r;` &&
             `return e.blocks.length?r=this.generateFileHtml(e):r=this.generateEmptyDiff(),this.makeFileDiffHtml(e,r)}).join(``\n``);return this.hoganUtils.render(Ne,"wrapper",{colorScheme:pe(this.config.colorSchem` &&
             `e),content:t})}makeFileDiffHtml(n,t){if(this.config.renderNothingWhenEmpty&&Array.isArray(n.blocks)&&n.blocks.length===0)return"";let e=this.hoganUtils.template(rt,this.config.wrapLines===!0?"wrapped-` &&
             `file-diff":"file-diff"),r=this.hoganUtils.template(Ne,"file-path"),l=this.hoganUtils.template(yn,"file"),s=this.hoganUtils.template(Nn,be(n));return e.render({file:n,fileHtmlId:me(n),diffs:t,filePath:` &&
             `r.render({fileDiffName:oe(n)},{fileIcon:l,fileTag:s})})}generateEmptyDiff(){return this.config.wrapLines===!0?{left:this.generateWrappedInfoHtml("File without changes"),right:""}:{right:"",left:this.h` &&
             `oganUtils.render(Ne,"empty-diff",{contentClass:"d2h-code-side-line",CSSLineClass:M})}}generateFileHtml(n){let t=ue(ce(e=>$(e.content,n.isCombined).content));return n.blocks.map(e=>{let r={left:this.ma` &&
             `keHeaderHtml(e.header,n),right:this.config.wrapLines===!0?"":this.makeHeaderHtml("")};return this.applyLineGroupping(e).forEach(([l,s,o])=>{if(s.length&&o.length&&!l.length)this.applyRematchMatching(s` &&
             `,o,t).map(([a,f])=>{let{left:h,right:v}=this.processChangedLines(n.isCombined,a,f);r.left+=h,r.right+=v});else if(l.length)l.forEach(a=>{let{prefix:f,content:h}=$(a.content,n.isCombined),{left:v,right` &&
             `:d}=this.generateLineHtml({type:M.CONTEXT,prefix:f,content:h,number:a.oldNumber},{type:M.CONTEXT,prefix:f,content:h,number:a.newNumber});r.left+=v,r.right+=d,this.appendNoNewlineHtml(r,a.noNewline,a.n` &&
             `oNewline)});else if(s.length||o.length){let{left:a,right:f}=this.processChangedLines(n.isCombined,s,o);r.left+=a,r.right+=f}else console.error("Unknown state reached while processing groups of lines",` &&
             `l,s,o)}),r}).reduce((e,r)=>({left:e.left+r.left,right:e.right+r.right}),{left:"",right:""})}applyLineGroupping(n){let t=[],e=[],r=[];for(let l=0;l<n.lines.length;l++){let s=n.lines[l];(s.type!==F.INSE` &&
             `RT&&r.length||s.type===F.CONTEXT&&e.length>0)&&(t.push([[],e,r]),e=[],r=[]),s.type===F.CONTEXT?t.push([[s],[],[]]):s.type===F.INSERT&&e.length===0?t.push([[],[],[s]]):s.type===F.INSERT&&e.length>0?r.p` &&
             `ush(s):s.type===F.DELETE&&e.push(s)}return(e.length||r.length)&&t.push([[],e,r]),t}applyRematchMatching(n,t,e){let r=n.length*t.length,l=He(n.concat(t).map(o=>o.content.length));return r<this.config.m` &&
             `atchingMaxComparisons&&l<this.config.maxLineSizeInBlockForComparison&&(this.config.matching==="lines"||this.config.matching==="words")?e(n,t):[[n,t]]}makeHeaderHtml(n,t){let e=t?.isTooBig?n:ee(n);retu` &&
             `rn this.config.wrapLines===!0?this.generateWrappedInfoHtml(e):this.hoganUtils.render(Ne,"block-header",{CSSLineClass:M,blockHeader:e,lineClass:"d2h-code-side-linenumber",contentClass:"d2h-code-side-li` &&
             `ne"})}processChangedLines(n,t,e){let r={right:"",left:""},l=Math.max(t.length,e.length);for(let s=0;s<l;s++){let o=t[s],a=e[s],f=o!==void 0&&a!==void 0?We(o.content,a.content,n,this.config):void 0,h=o` &&
             `!==void 0&&o.oldNumber!==void 0?Object.assign(Object.assign({},f!==void 0?{prefix:f.oldLine.prefix,content:f.oldLine.content,type:M.DELETE_CHANGES}:Object.assign(Object.assign({},$(o.content,n)),{type` &&
             `:he(o.type)})),{number:o.oldNumber}):void 0,v=a!==void 0&&a.newNumber!==void 0?Object.assign(Object.assign({},f!==void 0?{prefix:f.newLine.prefix,content:f.newLine.content,type:M.INSERT_CHANGES}:Objec` &&
             `t.assign(Object.assign({},$(a.content,n)),{type:he(a.type)})),{number:a.newNumber}):void 0,{left:d,right:c}=this.generateLineHtml(h,v);r.left+=d,r.right+=c,this.appendNoNewlineHtml(r,o?.noNewline,a?.n` &&
             `oNewline)}return r}appendNoNewlineHtml(n,t,e){if(t===void 0&&e===void 0)return;let{left:r,right:l}=this.generateLineHtml(t===void 0?void 0:we(t),e===void 0?void 0:we(e));n.left+=r,n.right+=l}generateL` &&
             `ineHtml(n,t){return this.config.wrapLines===!0?{left:this.generateWrappedLineHtml(n,t),right:""}:{left:this.generateSingleHtml(n),right:this.generateSingleHtml(t)}}generateSingleHtml(n){return this.ho` &&
             `ganUtils.render(Ne,"line",this.lineTemplateData(n))}generateWrappedLineHtml(n,t){return this.hoganUtils.render(rt,"wrapped-line",{sides:[this.lineTemplateData(n),this.lineTemplateData(t)]})}generateWr` &&
             `appedInfoHtml(n){return this.hoganUtils.render(rt,"wrapped-info",{content:n})}lineTemplateData(n){let t="d2h-code-side-linenumber",e="d2h-code-side-line";return{type:n?.type||``${M.CONTEXT} d2h-emptyp` &&
             `laceholder``,lineClass:n!==void 0?t:``${t} d2h-code-side-emptyplaceholder``,contentClass:n!==void 0?e:``${e} d2h-code-side-emptyplaceholder``,prefix:n?.prefix===" "?"&nbsp;":n?.prefix,content:n!==void` &&
             ` 0?Oe(n.content,this.config.showInvisibles):void 0,lineNumber:n?.number}}};var ft=ct(ot());var O=ct(ot()),I={};I["file-summary-line"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b` &&
             `(t=t||""),e.b('<li class="d2h-file-list-line">'),e.b(``\n``+t),e.b('    <span class="d2h-file-name-wrapper">'),e.b(``\n``+t),e.b(e.rp("<fileIcon0",i,n,"      ")),e.b('      <a href="#'),e.b(e.v(e.f("f` &&
             `ileHtmlId",i,n,0))),e.b('" class="d2h-file-name">'),e.b(e.v(e.f("fileName",i,n,0))),e.b("</a>"),e.b(``\n``+t),e.b('      <span class="d2h-file-stats">'),e.b(``\n``+t),e.b('          <span class="d2h-l` &&
             `ines-added">'),e.b(e.v(e.f("addedLines",i,n,0))),e.b("</span>"),e.b(``\n``+t),e.b('          <span class="d2h-lines-deleted">'),e.b(e.v(e.f("deletedLines",i,n,0))),e.b("</span>"),e.b(``\n``+t),e.b("  ` &&
             `    </span>"),e.b(``\n``+t),e.b("    </span>"),e.b(``\n``+t),e.b("</li>"),e.fl()},partials:{"<fileIcon0":{name:"fileIcon",partials:{},subs:{}}},subs:{}});I["file-summary-wrapper"]=new O.default.Templa` &&
             `te({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b('<div class="d2h-file-list-wrapper '),e.b(e.v(e.f("colorScheme",i,n,0))),e.b('">'),e.b(``\n``+t),e.b('    <div class="d2h-file-list-header">` &&
             `'),e.b(``\n``+t),e.b('        <span class="d2h-file-list-title">Files changed ('),e.b(e.v(e.f("filesNumber",i,n,0))),e.b(")</span>"),e.b(``\n``+t),e.b('        <a class="d2h-file-switch d2h-hide">hide` &&
             `</a>'),e.b(``\n``+t),e.b('        <a class="d2h-file-switch d2h-show">show</a>'),e.b(``\n``+t),e.b("    </div>"),e.b(``\n``+t),e.b('    <ol class="d2h-file-list">'),e.b(``\n``+t),e.b("    "),e.b(e.t(e` &&
             `.f("files",i,n,0))),e.b(``\n``+t),e.b("    </ol>"),e.b(``\n``+t),e.b("</div>"),e.fl()},partials:{},subs:{}});I["generic-block-header"]=new O.default.Template({code:function(i,n,t){var e=this;return e.` &&
             `b(t=t||""),e.b("<tr>"),e.b(``\n``+t),e.b('    <td class="'),e.b(e.v(e.f("lineClass",i,n,0))),e.b(" "),e.b(e.v(e.d("CSSLineClass.INFO",i,n,0))),e.b('"></td>'),e.b(``\n``+t),e.b('    <td class="'),e.b(e` &&
             `.v(e.d("CSSLineClass.INFO",i,n,0))),e.b('">'),e.b(``\n``+t),e.b('        <div class="'),e.b(e.v(e.f("contentClass",i,n,0))),e.b('">'),e.s(e.f("blockHeader",i,n,1),i,n,0,156,173,"{{ }}")&&(e.rs(i,n,fun` &&
             `ction(r,l,s){s.b(s.t(s.f("blockHeader",r,l,0)))}),i.pop()),e.s(e.f("blockHeader",i,n,1),i,n,1,0,0,"")||e.b("&nbsp;"),e.b("</div>"),e.b(``\n``+t),e.b("    </td>"),e.b(``\n``+t),e.b("</tr>"),e.fl()},par`.
    result = result &&
             `tials:{},subs:{}});I["generic-empty-diff"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b("<tr>"),e.b(``\n``+t),e.b('    <td class="'),e.b(e.v(e.d("CSSLineClass.INFO",` &&
             `i,n,0))),e.b('">'),e.b(``\n``+t),e.b('        <div class="'),e.b(e.v(e.f("contentClass",i,n,0))),e.b('">'),e.b(``\n``+t),e.b("            File without changes"),e.b(``\n``+t),e.b("        </div>"),e.b` &&
             `(``\n``+t),e.b("    </td>"),e.b(``\n``+t),e.b("</tr>"),e.fl()},partials:{},subs:{}});I["generic-file-path"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b('<span class` &&
             `="d2h-file-name-wrapper">'),e.b(``\n``+t),e.b(e.rp("<fileIcon0",i,n,"    ")),e.b('    <span class="d2h-file-name">'),e.b(e.v(e.f("fileDiffName",i,n,0))),e.b("</span>"),e.b(``\n``+t),e.b(e.rp("<fileTag` &&
             `1",i,n,"    ")),e.b("</span>"),e.b(``\n``+t),e.b('<label class="d2h-file-collapse">'),e.b(``\n``+t),e.b('    <input class="d2h-file-collapse-input" type="checkbox" name="viewed" value="viewed">'),e.b(` &&
             ```\n``+t),e.b("    Viewed"),e.b(``\n``+t),e.b("</label>"),e.fl()},partials:{"<fileIcon0":{name:"fileIcon",partials:{},subs:{}},"<fileTag1":{name:"fileTag",partials:{},subs:{}}},subs:{}});I["generic-li` &&
             `ne"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b("<tr>"),e.b(``\n``+t),e.b('    <td class="'),e.b(e.v(e.f("lineClass",i,n,0))),e.b(" "),e.b(e.v(e.f("type",i,n,0))),` &&
             `e.b('">'),e.b(``\n``+t),e.b("      "),e.b(e.t(e.f("lineNumber",i,n,0))),e.b(``\n``+t),e.b("    </td>"),e.b(``\n``+t),e.b('    <td class="'),e.b(e.v(e.f("type",i,n,0))),e.b('">'),e.b(``\n``+t),e.b('   ` &&
             `     <div class="'),e.b(e.v(e.f("contentClass",i,n,0))),e.b('">'),e.b(``\n``+t),e.s(e.f("prefix",i,n,1),i,n,0,162,238,"{{ }}")&&(e.rs(i,n,function(r,l,s){s.b('            <span class="d2h-code-line-pr` &&
             `efix">'),s.b(s.t(s.f("prefix",r,l,0))),s.b("</span>"),s.b(``\n``+t)}),i.pop()),e.s(e.f("prefix",i,n,1),i,n,1,0,0,"")||(e.b('            <span class="d2h-code-line-prefix">&nbsp;</span>'),e.b(``\n``+t)` &&
             `),e.s(e.f("content",i,n,1),i,n,0,371,445,"{{ }}")&&(e.rs(i,n,function(r,l,s){s.b('            <span class="d2h-code-line-ctn">'),s.b(s.t(s.f("content",r,l,0))),s.b("</span>"),s.b(``\n``+t)}),i.pop()),` &&
             `e.s(e.f("content",i,n,1),i,n,1,0,0,"")||(e.b('            <span class="d2h-code-line-ctn"><br></span>'),e.b(``\n``+t)),e.b("        </div>"),e.b(``\n``+t),e.b("    </td>"),e.b(``\n``+t),e.b("</tr>"),e` &&
             `.fl()},partials:{},subs:{}});I["generic-wrapper"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b('<div class="d2h-wrapper '),e.b(e.v(e.f("colorScheme",i,n,0))),e.b('">` &&
             `'),e.b(``\n``+t),e.b("    "),e.b(e.t(e.f("content",i,n,0))),e.b(``\n``+t),e.b("</div>"),e.fl()},partials:{},subs:{}});I["icon-file-added"]=new O.default.Template({code:function(i,n,t){var e=this;retur` &&
             `n e.b(t=t||""),e.b('<svg aria-hidden="true" class="d2h-icon d2h-added" height="16" title="added" version="1.1" viewBox="0 0 14 16"'),e.b(``\n``+t),e.b('     width="14">'),e.b(``\n``+t),e.b('    <path ` &&
             `d="M13 1H1C0.45 1 0 1.45 0 2v12c0 0.55 0.45 1 1 1h12c0.55 0 1-0.45 1-1V2c0-0.55-0.45-1-1-1z m0 13H1V2h12v12zM6 9H3V7h3V4h2v3h3v2H8v3H6V9z"></path>'),e.b(``\n``+t),e.b("</svg>"),e.fl()},partials:{},sub` &&
             `s:{}});I["icon-file-changed"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b('<svg aria-hidden="true" class="d2h-icon d2h-changed" height="16" title="modified" version` &&
             `="1.1"'),e.b(``\n``+t),e.b('     viewBox="0 0 14 16" width="14">'),e.b(``\n``+t),e.b('    <path d="M13 1H1C0.45 1 0 1.45 0 2v12c0 0.55 0.45 1 1 1h12c0.55 0 1-0.45 1-1V2c0-0.55-0.45-1-1-1z m0 13H1V2h12` &&
             `v12zM4 8c0-1.66 1.34-3 3-3s3 1.34 3 3-1.34 3-3 3-3-1.34-3-3z"></path>'),e.b(``\n``+t),e.b("</svg>"),e.fl()},partials:{},subs:{}});I["icon-file-deleted"]=new O.default.Template({code:function(i,n,t){va` &&
             `r e=this;return e.b(t=t||""),e.b('<svg aria-hidden="true" class="d2h-icon d2h-deleted" height="16" title="removed" version="1.1"'),e.b(``\n``+t),e.b('     viewBox="0 0 14 16" width="14">'),e.b(``\n``+` &&
             `t),e.b('    <path d="M13 1H1C0.45 1 0 1.45 0 2v12c0 0.55 0.45 1 1 1h12c0.55 0 1-0.45 1-1V2c0-0.55-0.45-1-1-1z m0 13H1V2h12v12zM11 9H3V7h8v2z"></path>'),e.b(``\n``+t),e.b("</svg>"),e.fl()},partials:{},` &&
             `subs:{}});I["icon-file-renamed"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b('<svg aria-hidden="true" class="d2h-icon d2h-moved" height="16" title="renamed" version` &&
             `="1.1"'),e.b(``\n``+t),e.b('     viewBox="0 0 14 16" width="14">'),e.b(``\n``+t),e.b('    <path d="M6 9H3V7h3V4l5 4-5 4V9z m8-7v12c0 0.55-0.45 1-1 1H1c-0.55 0-1-0.45-1-1V2c0-0.55 0.45-1 1-1h12c0.55 0 ` &&
             `1 0.45 1 1z m-1 0H1v12h12V2z"></path>'),e.b(``\n``+t),e.b("</svg>"),e.fl()},partials:{},subs:{}});I["icon-file"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b('<svg a` &&
             `ria-hidden="true" class="d2h-icon" height="16" version="1.1" viewBox="0 0 12 16" width="12">'),e.b(``\n``+t),e.b('    <path d="M6 5H2v-1h4v1zM2 8h7v-1H2v1z m0 2h7v-1H2v1z m0 2h7v-1H2v1z m10-7.5v9.5c0 ` &&
             `0.55-0.45 1-1 1H1c-0.55 0-1-0.45-1-1V2c0-0.55 0.45-1 1-1h7.5l3.5 3.5z m-1 0.5L8 2H1v12h10V5z"></path>'),e.b(``\n``+t),e.b("</svg>"),e.fl()},partials:{},subs:{}});I["line-by-line-file-diff"]=new O.defa` &&
             `ult.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b('<div id="'),e.b(e.v(e.f("fileHtmlId",i,n,0))),e.b('" class="d2h-file-wrapper" data-lang="'),e.b(e.v(e.d("file.language",i,n,0))),` &&
             `e.b('">'),e.b(``\n``+t),e.b('    <div class="d2h-file-header">'),e.b(``\n``+t),e.b("    "),e.b(e.t(e.f("filePath",i,n,0))),e.b(``\n``+t),e.b("    </div>"),e.b(``\n``+t),e.b('    <div class="d2h-file-d` &&
             `iff'),e.s(e.f("wrapLines",i,n,1),i,n,0,188,203,"{{ }}")&&(e.rs(i,n,function(r,l,s){s.b(" d2h-wrap-lines")}),i.pop()),e.b('">'),e.b(``\n``+t),e.b('        <div class="d2h-code-wrapper">'),e.b(``\n``+t)` &&
             `,e.b('            <table class="d2h-diff-table">'),e.b(``\n``+t),e.b('                <tbody class="d2h-diff-tbody">'),e.b(``\n``+t),e.b("                "),e.b(e.t(e.f("diffs",i,n,0))),e.b(``\n``+t),` &&
             `e.b("                </tbody>"),e.b(``\n``+t),e.b("            </table>"),e.b(``\n``+t),e.b("        </div>"),e.b(``\n``+t),e.b("    </div>"),e.b(``\n``+t),e.b("</div>"),e.fl()},partials:{},subs:{}});` &&
             `I["line-by-line-numbers"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b('<div class="line-num1">'),e.b(e.v(e.f("oldNumber",i,n,0))),e.b("</div>"),e.b(``\n``+t),e.b('<` &&
             `div class="line-num2">'),e.b(e.v(e.f("newNumber",i,n,0))),e.b("</div>"),e.fl()},partials:{},subs:{}});I["side-by-side-file-diff"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t` &&
             `||""),e.b('<div id="'),e.b(e.v(e.f("fileHtmlId",i,n,0))),e.b('" class="d2h-file-wrapper" data-lang="'),e.b(e.v(e.d("file.language",i,n,0))),e.b('">'),e.b(``\n``+t),e.b('    <div class="d2h-file-header` &&
             `">'),e.b(``\n``+t),e.b("      "),e.b(e.t(e.f("filePath",i,n,0))),e.b(``\n``+t),e.b("    </div>"),e.b(``\n``+t),e.b('    <div class="d2h-files-diff">'),e.b(``\n``+t),e.b('        <div class="d2h-file-s` &&
             `ide-diff">'),e.b(``\n``+t),e.b('            <div class="d2h-code-wrapper">'),e.b(``\n``+t),e.b('                <table class="d2h-diff-table">'),e.b(``\n``+t),e.b('                    <tbody class="d2` &&
             `h-diff-tbody">'),e.b(``\n``+t),e.b("                    "),e.b(e.t(e.d("diffs.left",i,n,0))),e.b(``\n``+t),e.b("                    </tbody>"),e.b(``\n``+t),e.b("                </table>"),e.b(``\n``+` &&
             `t),e.b("            </div>"),e.b(``\n``+t),e.b("        </div>"),e.b(``\n``+t),e.b('        <div class="d2h-file-side-diff">'),e.b(``\n``+t),e.b('            <div class="d2h-code-wrapper">'),e.b(``\n` &&
             ```+t),e.b('                <table class="d2h-diff-table">'),e.b(``\n``+t),e.b('                    <tbody class="d2h-diff-tbody">'),e.b(``\n``+t),e.b("                    "),e.b(e.t(e.d("diffs.right",` &&
             `i,n,0))),e.b(``\n``+t),e.b("                    </tbody>"),e.b(``\n``+t),e.b("                </table>"),e.b(``\n``+t),e.b("            </div>"),e.b(``\n``+t),e.b("        </div>"),e.b(``\n``+t),e.b("` &&
             `    </div>"),e.b(``\n``+t),e.b("</div>"),e.fl()},partials:{},subs:{}});I["side-by-side-wrapped-file-diff"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b('<div id="'),` &&
             `e.b(e.v(e.f("fileHtmlId",i,n,0))),e.b('" class="d2h-file-wrapper" data-lang="'),e.b(e.v(e.d("file.language",i,n,0))),e.b('">'),e.b(``\n``+t),e.b('    <div class="d2h-file-header">'),e.b(``\n``+t),e.b(` &&
             `"      "),e.b(e.t(e.f("filePath",i,n,0))),e.b(``\n``+t),e.b("    </div>"),e.b(``\n``+t),e.b('    <div class="d2h-files-diff d2h-wrap-lines">'),e.b(``\n``+t),e.b('        <div class="d2h-code-wrapper">` &&
             `'),e.b(``\n``+t),e.b('            <table class="d2h-diff-table">'),e.b(``\n``+t),e.b("                <colgroup><col><col><col><col></colgroup>"),e.b(``\n``+t),e.b('                <tbody class="d2h-d` &&
             `iff-tbody">'),e.b(``\n``+t),e.b("                "),e.b(e.t(e.d("diffs.left",i,n,0))),e.b(``\n``+t),e.b("                </tbody>"),e.b(``\n``+t),e.b("            </table>"),e.b(``\n``+t),e.b("       ` &&
             ` </div>"),e.b(``\n``+t),e.b("    </div>"),e.b(``\n``+t),e.b("</div>"),e.fl()},partials:{},subs:{}});I["side-by-side-wrapped-info"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=` &&
             `t||""),e.b("<tr>"),e.b(``\n``+t),e.b('    <td colspan="4" class="d2h-info">'),e.b(``\n``+t),e.b('        <div class="d2h-code-side-line">'),e.s(e.f("content",i,n,1),i,n,0,95,108,"{{ }}")&&(e.rs(i,n,fu` &&
             `nction(r,l,s){s.b(s.t(s.f("content",r,l,0)))}),i.pop()),e.s(e.f("content",i,n,1),i,n,1,0,0,"")||e.b("&nbsp;"),e.b("</div>"),e.b(``\n``+t),e.b("    </td>"),e.b(``\n``+t),e.b("</tr>"),e.fl()},partials:{` &&
             `},subs:{}});I["side-by-side-wrapped-line"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b("<tr>"),e.b(``\n``+t),e.s(e.f("sides",i,n,1),i,n,0,19,421,"{{ }}")&&(e.rs(i,n` &&
             `,function(r,l,s){s.b('    <td class="'),s.b(s.v(s.f("lineClass",r,l,0))),s.b(" "),s.b(s.v(s.f("type",r,l,0))),s.b('">'),s.b(``\n``+t),s.b("      "),s.b(s.t(s.f("lineNumber",r,l,0))),s.b(``\n``+t),s.b(` &&
             `"    </td>"),s.b(``\n``+t),s.b('    <td class="'),s.b(s.v(s.f("type",r,l,0))),s.b('">'),s.b(``\n``+t),s.b('        <div class="'),s.b(s.v(s.f("contentClass",r,l,0))),s.b('">'),s.b(``\n``+t),s.b('     ` &&
             `       <span class="d2h-code-line-prefix">'),s.s(s.f("prefix",r,l,1),r,l,0,216,228,"{{ }}")&&(s.rs(r,l,function(o,a,f){f.b(f.t(f.f("prefix",o,a,0)))}),r.pop()),s.s(s.f("prefix",r,l,1),r,l,1,0,0,"")||s` &&
             `.b("&nbsp;"),s.b("</span>"),s.b(``\n``+t),s.b('            <span class="d2h-code-line-ctn">'),s.s(s.f("content",r,l,1),r,l,0,331,344,"{{ }}")&&(s.rs(r,l,function(o,a,f){f.b(f.t(f.f("content",o,a,0)))}` &&
             `),r.pop()),s.s(s.f("content",r,l,1),r,l,1,0,0,"")||s.b("<br>"),s.b("</span>"),s.b(``\n``+t),s.b("        </div>"),s.b(``\n``+t),s.b("    </td>"),s.b(``\n``+t)}),i.pop()),e.b("</tr>"),e.fl()},partials:` &&
             `{},subs:{}});I["tag-file-added"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b('<span class="d2h-tag d2h-added d2h-added-tag">ADDED</span>'),e.fl()},partials:{},subs:` &&
             `{}});I["tag-file-changed"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b('<span class="d2h-tag d2h-changed d2h-changed-tag">CHANGED</span>'),e.fl()},partials:{},subs:` &&
             `{}});I["tag-file-deleted"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b('<span class="d2h-tag d2h-deleted d2h-deleted-tag">DELETED</span>'),e.fl()},partials:{},subs:` &&
             `{}});I["tag-file-renamed"]=new O.default.Template({code:function(i,n,t){var e=this;return e.b(t=t||""),e.b('<span class="d2h-tag d2h-moved d2h-moved-tag">RENAMED</span>'),e.fl()},partials:{},subs:{}})` &&
             `;var Te=class{constructor({compiledTemplates:n={},rawTemplates:t={}}){let e=Object.entries(t).reduce((r,[l,s])=>{let o=ft.default.compile(s,{asString:!1});return Object.assign(Object.assign({},r),{[l]` &&
             `:o})},{});this.preCompiledTemplates=Object.assign(Object.assign(Object.assign({},I),n),e)}static compile(n){return ft.default.compile(n,{asString:!1})}render(n,t,e,r,l){let s=this.templateKey(n,t);try` &&
             `{return this.preCompiledTemplates[s].render(e,r,l)}catch{throw new Error(``Could not find template to render '${s}'``)}}template(n,t){return this.preCompiledTemplates[this.templateKey(n,t)]}templateKe` &&
             `y(n,t){return``${n}-${t}``}};var Wt=Object.assign(Object.assign(Object.assign({},it),st),{outputFormat:ut.LINE_BY_LINE,drawFileList:!0});function Ut(i,n={}){return Ae(i,Object.assign(Object.assign({},` &&
             `Wt),n))}function Mt(i,n={}){let t=Object.assign(Object.assign({},Wt),n),e=typeof i=="string"?Ae(i,t):i,r=new Te(t),{colorScheme:l}=t,s={colorScheme:l},o=t.drawFileList?new Ue(r,s).render(e):"",a=t.out` &&
             `putFormat==="side-by-side"?new Ce(r,t).render(e):new ye(r,t).render(e);return o+a}return _t(Tn)})();` && |\n|.

  ENDMETHOD.

ENDCLASS.
