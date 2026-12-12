* =====================================================================
* GENERATED FILE - DO NOT EDIT
* lib/diff2html.js - diff2html@3.8.16 tools/diff2html-entry.mjs
* Licence: MIT - the text is in LICENSES-THIRD-PARTY.txt of
* abap2UI5-addons/custom-controls.
* An esbuild bundle of that file and what it imports, as a terser print.
* Served as z2ui5-name=lib/diff2html.js, hash 764a74a0ccbec9db.
*
* The copyright notices and licence texts of what this file carries:
*
* ============================================================================
* diff2html 3.8.16  -  MIT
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
CLASS /z2ui5/cl_cci_lib_difhtml DEFINITION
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


CLASS /z2ui5/cl_cci_lib_difhtml IMPLEMENTATION.

  METHOD get.

    result = part_01( ).

  ENDMETHOD.

  METHOD part_01.

    result = `/*! diff2html 3.8.16 - MIT` && |\n| &&
             ` * Copyright 2014-2016 Rodrigo Fernandes https://rtfpessoa.github.io/` && |\n| &&
             ` * Copyright (c) 2009-2015, Kevin Decker <kpdecker@gmail.com>` && |\n| &&
             ` * The licence texts: the header of the ABAP class that serves this file, and` && |\n| &&
             ` * LICENSES-THIRD-PARTY.txt of https://github.com/abap2UI5-addons/custom-controls */` && |\n| &&
             `var z2ui5CciDiff2Html=(()=>{var dt=Object.create;var Me=Object.defineProperty;var ct=Object.getOwnPropertyDescriptor;var ut=Object.getOwnPropertyNames;var ht=Object.getPrototypeOf,pt=Object.prototype.` &&
             `hasOwnProperty;var Ye=(t,n)=>()=>{try{return n||t((n={exports:{}}).exports,n),n.exports}catch(i){throw n=0,i}},mt=(t,n)=>{for(var i in n)Me(t,i,{get:n[i],enumerable:!0})},Tn=(t,n,i,e)=>{if(n&&typeof n` &&
             `=="object"||typeof n=="function")for(let s of ut(n))!pt.call(t,s)&&s!==i&&Me(t,s,{get:()=>n[s],enumerable:!(e=ct(n,s))||e.enumerable});return t};var Ln=(t,n,i)=>(i=t!=null?dt(ht(t)):{},Tn(n||!t||!t.__` &&
             `esModule?Me(i,"default",{value:t,enumerable:!0}):i,t)),gt=t=>Tn(Me({},"__esModule",{value:!0}),t);var nt=Ye(yn=>{(function(t){var n=/\S/,i=/\"/g,e=/\n/g,s=/\r/g,l=/\\/g,r=/\u2028/,a=/\u2029/;t.tags={"` &&
             `#":1,"^":2,"<":3,$:4,"/":5,"!":6,">":7,"=":8,_v:9,"{":10,"&":11,_t:12},t.scan=function(m,x){var E=m.length,B=0,X=1,oe=2,I=B,ae=null,me=null,j="",A=[],ee=!1,O=0,fe=0,J="{{",_="}}";function We(){j.lengt` &&
             `h>0&&(A.push({tag:"_t",text:new String(j)}),j="")}function ge(){for(var S=!0,w=fe;w<A.length;w++)if(S=t.tags[A[w].tag]<t.tags._v||A[w].tag=="_t"&&A[w].text.match(n)===null,!S)return!1;return S}functio` &&
             `n de(S,w){if(We(),S&&ge())for(var V=fe,G;V<A.length;V++)A[V].text&&((G=A[V+1])&&G.tag==">"&&(G.indent=A[V].text.toString()),A.splice(V,1));else w||A.push({tag:``\n``});ee=!1,fe=A.length}function y(S,w` &&
             `){var V="="+_,G=S.indexOf(V,w),se=f(S.substring(S.indexOf("=",w)+1,G)).split(" ");return J=se[0],_=se[se.length-1],G+V.length-1}for(x&&(x=x.split(" "),J=x[0],_=x[1]),O=0;O<E;O++)I==B?c(J,m,O)?(--O,We(` &&
             `),I=X):m.charAt(O)==``\n``?de(ee):j+=m.charAt(O):I==X?(O+=J.length-1,me=t.tags[m.charAt(O+1)],ae=me?m.charAt(O+1):"_v",ae=="="?(O=y(m,O),I=B):(me&&O++,I=oe),ee=O):c(_,m,O)?(A.push({tag:ae,n:f(j),otag:` &&
             `J,ctag:_,i:ae=="/"?ee-J.length:O+_.length}),j="",O+=_.length-1,I=B,ae=="{"&&(_=="}}"?O++:o(A[A.length-1]))):j+=m.charAt(O);return de(ee,!0),A};function o(h){h.n.substr(h.n.length-1)==="}"&&(h.n=h.n.su` &&
             `bstring(0,h.n.length-1))}function f(h){return h.trim?h.trim():h.replace(/^\s*|\s*$/g,"")}function c(h,m,x){if(m.charAt(x)!=h.charAt(0))return!1;for(var E=1,B=h.length;E<B;E++)if(m.charAt(x+E)!=h.charA` &&
             `t(E))return!1;return!0}var p={_t:!0,"\n":!0,$:!0,"/":!0};function d(h,m,x,E){var B=[],X=null,oe=null,I=null;for(oe=x[x.length-1];h.length>0;){if(I=h.shift(),oe&&oe.tag=="<"&&!(I.tag in p))throw new Er` &&
             `ror("Illegal content in < super tag.");if(t.tags[I.tag]<=t.tags.$||u(I,E))x.push(I),I.nodes=d(h,I.tag,x,E);else if(I.tag=="/"){if(x.length===0)throw new Error("Closing tag without opener: /"+I.n);if(X` &&
             `=x.pop(),I.n!=X.n&&!b(I.n,X.n,E))throw new Error("Nesting error: "+X.n+" vs. "+I.n);return X.end=I.i,B}else I.tag==``\n``&&(I.last=h.length==0||h[0].tag==``\n``);B.push(I)}if(x.length>0)throw new Erro` &&
             `r("missing closing tag: "+x.pop().n);return B}function u(h,m){for(var x=0,E=m.length;x<E;x++)if(m[x].o==h.n)return h.tag="#",!0}function b(h,m,x){for(var E=0,B=x.length;E<B;E++)if(x[E].c==h&&x[E].o==m` &&
             `)return!0}function g(h){var m=[];for(var x in h)m.push('"'+v(x)+'": function(c,p,t,i) {'+h[x]+"}");return"{ "+m.join(",")+" }"}function C(h){var m=[];for(var x in h.partials)m.push('"'+v(x)+'":{name:"` &&
             `'+v(h.partials[x].name)+'", '+C(h.partials[x])+"}");return"partials: {"+m.join(",")+"}, subs: "+g(h.subs)}t.stringify=function(h,m,x){return"{code: function (c,p,i) { "+t.wrapMain(h.code)+" },"+C(h)+"` &&
             `}"};var H=0;t.generate=function(h,m,x){H=0;var E={code:"",subs:{},partials:{}};return t.walk(h,E),x.asString?this.stringify(E,m,x):this.makeTemplate(E,m,x)},t.wrapMain=function(h){return'var t=this;t.` &&
             `b(i=i||"");'+h+"return t.fl();"},t.template=t.Template,t.makeTemplate=function(h,m,x){var E=this.makePartials(h);return E.code=new Function("c","p","i",this.wrapMain(h.code)),new this.template(E,m,thi` &&
             `s,x)},t.makePartials=function(h){var m,x={subs:{},partials:h.partials,name:h.name};for(m in x.partials)x.partials[m]=this.makePartials(x.partials[m]);for(m in h.subs)x.subs[m]=new Function("c","p","t"` &&
             `,"i",h.subs[m]);return x};function v(h){return h.replace(l,"\\\\").replace(i,'\\"').replace(e,"\\n").replace(s,"\\r").replace(r,"\\u2028").replace(a,"\\u2029")}function N(h){return~h.indexOf(".")?"d":` &&
             `"f"}function L(h,m){var x="<"+(m.prefix||""),E=x+h.n+H++;return m.partials[E]={name:h.n,partials:{}},m.code+='t.b(t.rp("'+v(E)+'",c,p,"'+(h.indent||"")+'"));',E}t.codegen={"#":function(h,m){m.code+="i` &&
             `f(t.s(t."+N(h.n)+'("'+v(h.n)+'",c,p,1),c,p,0,'+h.i+","+h.end+',"'+h.otag+" "+h.ctag+'")){t.rs(c,p,function(c,p,t){',t.walk(h.nodes,m),m.code+="});c.pop();}"},"^":function(h,m){m.code+="if(!t.s(t."+N(h` &&
             `.n)+'("'+v(h.n)+'",c,p,1),c,p,1,0,0,"")){',t.walk(h.nodes,m),m.code+="};"},">":L,"<":function(h,m){var x={partials:{},code:"",subs:{},inPartial:!0};t.walk(h.nodes,x);var E=m.partials[L(h,m)];E.subs=x.` &&
             `subs,E.partials=x.partials},$:function(h,m){var x={subs:{},code:"",partials:m.partials,prefix:h.n};t.walk(h.nodes,x),m.subs[h.n]=x.code,m.inPartial||(m.code+='t.sub("'+v(h.n)+'",c,p,i);')},"\n":functi` &&
             `on(h,m){m.code+=q('"\\n"'+(h.last?"":" + i"))},_v:function(h,m){m.code+="t.b(t.v(t."+N(h.n)+'("'+v(h.n)+'",c,p,0)));'},_t:function(h,m){m.code+=q('"'+v(h.text)+'"')},"{":F,"&":F};function F(h,m){m.cod` &&
             `e+="t.b(t.t(t."+N(h.n)+'("'+v(h.n)+'",c,p,0)));'}function q(h){return"t.b("+h+");"}t.walk=function(h,m){for(var x,E=0,B=h.length;E<B;E++)x=t.codegen[h[E].tag],x&&x(h[E],m);return m},t.parse=function(h` &&
             `,m,x){return x=x||{},d(h,"",[],x.sectionTags||[])},t.cache={},t.cacheKey=function(h,m){return[h,!!m.asString,!!m.disableLambda,m.delimiters,!!m.modelGet].join("||")},t.compile=function(h,m){m=m||{};va` &&
             `r x=t.cacheKey(h,m),E=this.cache[x];if(E){var B=E.partials;for(var X in B)delete B[X].instance;return E}return E=this.generate(this.parse(this.scan(h,m.delimiters),h,m),h,m),this.cache[x]=E}})(typeof ` &&
             `yn<"u"?yn:Hogan)});var tt=Ye(Cn=>{var li={};(function(t){t.Template=function(d,u,b,g){d=d||{},this.r=d.code||this.r,this.c=b,this.options=g||{},this.text=u||"",this.partials=d.partials||{},this.subs=d` &&
             `.subs||{},this.buf=""},t.Template.prototype={r:function(d,u,b){return""},v:c,t:f,render:function(u,b,g){return this.ri([u],b||{},g)},ri:function(d,u,b){return this.r(d,u,b)},ep:function(d,u){var b=thi` &&
             `s.partials[d],g=u[b.name];if(b.instance&&b.base==g)return b.instance;if(typeof g=="string"){if(!this.c)throw new Error("No compiler available.");g=this.c.compile(g,this.options)}if(!g)return null;if(t` &&
             `his.partials[d].base=g,b.subs){u.stackText||(u.stackText={});for(key in b.subs)u.stackText[key]||(u.stackText[key]=this.activeSub!==void 0&&u.stackText[this.activeSub]?u.stackText[this.activeSub]:this` &&
             `.text);g=i(g,b.subs,b.partials,this.stackSubs,this.stackPartials,u.stackText)}return this.partials[d].instance=g,g},rp:function(d,u,b,g){var C=this.ep(d,b);return C?C.ri(u,b,g):""},rs:function(d,u,b){` &&
             `var g=d[d.length-1];if(!p(g)){b(d,u,this);return}for(var C=0;C<g.length;C++)d.push(g[C]),b(d,u,this),d.pop()},s:function(d,u,b,g,C,H,v){var N;return p(d)&&d.length===0?!1:(typeof d=="function"&&(d=thi` &&
             `s.ms(d,u,b,g,C,H,v)),N=!!d,!g&&N&&u&&u.push(typeof d=="object"?d:u[u.length-1]),N)},d:function(d,u,b,g){var C,H=d.split("."),v=this.f(H[0],u,b,g),N=this.options.modelGet,L=null;if(d==="."&&p(u[u.lengt` &&
             `h-2]))v=u[u.length-1];else for(var F=1;F<H.length;F++)C=n(H[F],v,N),C!==void 0?(L=v,v=C):v="";return g&&!v?!1:(!g&&typeof v=="function"&&(u.push(L),v=this.mv(v,u,b),u.pop()),v)},f:function(d,u,b,g){fo` &&
             `r(var C=!1,H=null,v=!1,N=this.options.modelGet,L=u.length-1;L>=0;L--)if(H=u[L],C=n(d,H,N),C!==void 0){v=!0;break}return v?(!g&&typeof C=="function"&&(C=this.mv(C,u,b)),C):g?!1:""},ls:function(d,u,b,g,` &&
             `C,H){var v=this.options.delimiters;return this.options.delimiters=H,this.b(this.ct(f(d.call(u,C,b)),u,g)),this.options.delimiters=v,!1},ct:function(d,u,b){if(this.options.disableLambda)throw new Error` &&
             `("Lambda features disabled.");return this.c.compile(d,this.options).render(u,b)},b:function(d){this.buf+=d},fl:function(){var d=this.buf;return this.buf="",d},ms:function(d,u,b,g,C,H,v){var N,L=u[u.le` &&
             `ngth-1],F=d.call(L);return typeof F=="function"?g?!0:(N=this.activeSub&&this.subsText&&this.subsText[this.activeSub]?this.subsText[this.activeSub]:this.text,this.ls(F,L,u,b,N.substring(C,H),v)):F},mv:` &&
             `function(d,u,b){var g=u[u.length-1],C=d.call(g);return typeof C=="function"?this.ct(f(C.call(g)),g,b):C},sub:function(d,u,b,g){var C=this.subs[d];C&&(this.activeSub=d,C(u,b,this,g),this.activeSub=!1)}` &&
             `};function n(d,u,b){var g;return u&&typeof u=="object"&&(u[d]!==void 0?g=u[d]:b&&u.get&&typeof u.get=="function"&&(g=u.get(d))),g}function i(d,u,b,g,C,H){function v(){}v.prototype=d;function N(){}N.pr` &&
             `ototype=d.subs;var L,F=new v;F.subs=new N,F.subsText={},F.buf="",g=g||{},F.stackSubs=g,F.subsText=H;for(L in u)g[L]||(g[L]=u[L]);for(L in g)F.subs[L]=g[L];C=C||{},F.stackPartials=C;for(L in b)C[L]||(C` &&
             `[L]=b[L]);for(L in C)F.partials[L]=C[L];return F}var e=/&/g,s=/</g,l=/>/g,r=/\'/g,a=/\"/g,o=/[&<>\"\']/;function f(d){return String(d??"")}function c(d){return d=f(d),o.test(d)?d.replace(e,"&amp;").re` &&
             `place(s,"&lt;").replace(l,"&gt;").replace(r,"&#39;").replace(a,"&quot;"):d}var p=Array.isArray||function(d){return Object.prototype.toString.call(d)==="[object Array]"}})(typeof Cn<"u"?Cn:li)});var Nn` &&
             `=Ye((qi,it)=>{var qe=nt();qe.Template=tt().Template;qe.template=qe.Template;it.exports=qe});var ci={};mt(ci,{createTwoFilesPatch:()=>hn,html:()=>ft,parse:()=>at});var bt=/^"(?:[^"\\]|\\.)*"/,Fn=/^"(?:` &&
             `[^"\\]|\\.)*"$/,Hn=/[\n\r\u2028\u2029]/;function Ue(t,n,i,{prefixed:e}){return e?i-n>2&&"abciow".includes(t[n])&&t[n+1]==="/":i>n}function vt(t,n){return Fn.test(t)||!t.includes('"')&&Ue(t,0,t.length,` &&
             `n)}function Dn(t,n,i){var e;if(t.startsWith('"')){let l=(e=bt.exec(t))===null||e===void 0?void 0:e[0];if(l===void 0||!t.startsWith(n,l.length))return null;let r=t.slice(l.length+n.length);return vt(r,` &&
             `i)?[l,r]:null}let s=t.indexOf('"');if(s!==-1){let l=s-n.length;if(l<0||!t.startsWith(n,l))return null;let r=t.slice(s);return Ue(t,0,l,i)&&Fn.test(r)?[t.slice(0,l),r]:null}for(let l=t.lastIndexOf(n);l` &&
             `!==-1;l=l>0?t.lastIndexOf(n,l-1):-1)if(Ue(t,l+n.length,t.length,i)&&Ue(t,0,l,i))return[t.slice(0,l),t.slice(l+n.length)];return null}function In(t){let n="diff --git ";return t.startsWith(n)?Dn(t.slic` &&
             `e(n.length)," ",{prefixed:!0}):null}function Pn(t){let n="Binary files ",i=" differ";return t.startsWith(n)&&t.endsWith(i)&&t.length>=n.length+i.length?t.slice(n.length,t.length-i.length):null}functio` &&
             `n Qe(t,n){let i=Pn(t);return i===null?null:Dn(i," and ",{prefixed:n})}function wt(t){let n=new Array(t.length).fill(0),i=0,e=0;for(let s=1;s<t.length;s++){for(s<e&&(n[s]=Math.min(e-s,n[s-i]));s+n[s]<t` &&
             `.length&&t[n[s]]===t[s+n[s]];)n[s]++;s+n[s]>e&&(i=s,e=s+n[s])}return n}function On(t){let n=Pn(t);if(n===null||n.length===0||Hn.test(n))return null;let i=" and ",e=wt(n.split("").reverse().join("")),s` &&
             `=null,l=-1;for(let r=n.indexOf(i);r!==-1;r=n.indexOf(i,r+1)){let a=n.length-r-i.length,o=r===0?0:e[n.length-r],f=Math.min(o,r,a);f>=l&&(s=[n.slice(0,r),n.slice(r+i.length)],l=f)}return s}var En=/\s\d{` &&
             `4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}(?:\.\d+)? [+-]\d{4}/g,xt=/\s/;function Wn(t){let n=-1;for(let s=t.length-1;s>=0;s--)if(Hn.test(t[s])){n=s;break}En.lastIndex=Math.max(0,n);let i=En.exec(t);if(i===null` &&
             `)return t;let e=i.index;for(;e>0&&xt.test(t[e-1]);)e--;return t.slice(0,e)}var W;(function(t){t.INSERT="insert",t.DELETE="delete",t.CONTEXT="context"})(W||(W={}));var Mn={LINE_BY_LINE:"line-by-line",S` &&
             `IDE_BY_SIDE:"side-by-side"},Un={LINES:"lines",WORDS:"words",NONE:"none"},kn={WORD:"word",CHAR:"char"},ce;(function(t){t.AUTO="auto",t.DARK="dark",t.LIGHT="light"})(ce||(ce={}));function An(t,n){let i=` &&
             `t.split(".");return i.length>1?i[i.length-1]:n}function Bn(t,n){return n.reduce((i,e)=>i||t.startsWith(e),!1)}var Rn=t=>t.startsWith("diff --git")||t.startsWith("diff --combined")||t.startsWith("diff ` &&
             `--cc"),jn=/^From (?:[0-9a-f]{40}|[0-9a-f]{64}) Mon Sep 17 00:00:00 2001$/,yt=13;function Ct(t){var n;let i=(n=/\r\n|\r|\n/.exec(t))===null||n===void 0?void 0:n[0];if(i==="\r"){let c=t.split(/\r\n?|\n/` &&
             `);return{rawLines:c,diffLines:c}}let e=t.split(``\n``);if(!t.includes("\r"))return{rawLines:e,diffLines:e};let s=i===``\r\n``?1:0,l=e.length-1,r=e.map((c,p)=>p<l?Nt(c):c.length),a=(c,p)=>Math.max(r[p]` &&
             `,c.length-s);if(e.some((c,p)=>St(c,r[p]))){let c={rawLines:[],diffLines:[]};return e.forEach((p,d)=>Tt(p,r[d],a(p,d),c)),c}let o=e.map((c,p)=>zn(c,r[p]));return{rawLines:e.map((c,p)=>{let d=a(c,p);ret` &&
             `urn d===r[p]?o[p]:zn(c,d)}),diffLines:o}}function Nt(t){let n=t.length;for(;n>0&&t.charCodeAt(n-1)===yt;)n--;return n}function St(t,n){let i=t.indexOf("\r");return i!==-1&&i<n}function zn(t,n){return ` &&
             `n===t.length?t:t.slice(0,n)}function Tt(t,n,i,e){let s=0;for(let l=t.indexOf("\r");l!==-1&&l<n;l=t.indexOf("\r",l+1)){let r=t.slice(s,l);e.rawLines.push(r),e.diffLines.push(r),s=l+1}e.rawLines.push(t.` &&
             `slice(s,i)),e.diffLines.push(t.slice(s,n))}var Lt={a:"\x07",b:"\b",t:"\t",n:``\n``,v:"\v",f:"\f",r:"\r",'"':'"',"\\":"\\"};function Gn(t){return t.length>=2&&t.startsWith('"')&&t.endsWith('"')}functio` &&
             `n ve(t){return Gn(t)?t.slice(1,-1).replace(/(?:\\[0-3][0-7]{2})+|\\([abtnvfr"\\])/g,(n,i)=>{if(i!==void 0)return Lt[i];let e=n.replace(/\\([0-3][0-7]{2})/g,(s,l)=>``%${parseInt(l,8).toString(16).padSt` &&
             `art(2,"0")}``);try{return decodeURIComponent(e)}catch{return n}}):t}var _n=["a/","b/","i/","w/","c/","o/"];function ne(t,n){let i=n!==void 0?[..._n,n]:_n,e=ve(t),s=i.find(l=>e.startsWith(l));return s?` &&
             `e.slice(s.length):e}function Vn(t,n,i){let e=t.slice(4);if(e.endsWith("\t"))e=e.slice(0,-1);else if(!n&&!Gn(e)){let s=e.indexOf("\t");s!==-1&&(e=e.slice(0,s)),e=Wn(e)}return ne(e,i)}function Ze(t,n={}` &&
             `){let i=[],e=null,s=null,l=null,r=null,a=null,o=null,f=null,c=null,p=null,d="--- ",u="+++ ",b="@@",g=/^old mode (\d{6})/,C=/^new mode (\d{6})/,H=/^deleted file mode (\d{6})/,v=/^new file mode (\d{6})/` &&
             `,N=/^copy from (.+)/,L=/^copy to (.+)/,F=/^rename from (.+)/,q=/^rename to (.+)/,h=/^similarity index (\d+)%/,m=/^dissimilarity index (\d+)%/,x=/^index ([\da-z]+)\.\.([\da-z]+)\s*(\d{6})?/,E=/^GIT bin`.
    result = result &&
             `ary patch/,B=/^diff --(?:cc|combined) (.+)/,X=/^index ([\da-z]+),([\da-z]+)\.\.([\da-z]+)/,oe=/^mode (\d{6}),(\d{6})\.\.(\d{6})/,I=/^new file mode (\d{6})/,ae=/^deleted file mode (\d{6}),(\d{6})/,{raw` &&
             `Lines:me,diffLines:j}=Ct(t),A=jn.test(j[0]),ee=!1;function O(){s!==null&&e!==null&&(e.blocks.push(s),s=null)}function fe(){e!==null&&(!e.oldName&&c!==null&&(e.oldName=c),!e.newName&&p!==null&&(e.newNa` &&
             `me=p),e.newName&&(i.push(e),e=null)),c=null,p=null}function J(){O(),fe(),e={blocks:[],deletedLines:0,addedLines:0}}function _(y){O();let S;e!==null&&(o=null,f=null,(S=/^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:` &&
             `,(\d+))? @@.*/.exec(y))?(e.isCombined=!1,l=parseInt(S[1],10),a=parseInt(S[3],10),A&&(o=S[2]===void 0?1:parseInt(S[2],10),f=S[4]===void 0?1:parseInt(S[4],10))):(S=/^@@@ -(\d+)(?:,\d+)? -(\d+)(?:,\d+)? ` &&
             `\+(\d+)(?:,\d+)? @@@.*/.exec(y))?(e.isCombined=!0,l=parseInt(S[1],10),r=parseInt(S[2],10),a=parseInt(S[3],10)):(y.startsWith(b)&&console.error("Failed to parse lines, starting in 0!"),l=0,a=0,e.isComb` &&
             `ined=!1)),s={lines:[],oldStartLine:l,oldStartLine2:r,newStartLine:a,header:y}}function We(y){if(e===null||s===null||l===null||a===null)return;let S={content:y},w=e.isCombined?["+ "," +","++"]:["+"],V=` &&
             `e.isCombined?["- "," -","--"]:["-"],G=Bn(y,w),se=!G&&Bn(y,V);o!==null&&f!==null&&(G||o--,se||f--),G?(e.addedLines++,S.type=W.INSERT,S.oldNumber=void 0,S.newNumber=a++):se?(e.deletedLines++,S.type=W.DE` &&
             `LETE,S.oldNumber=l++,S.newNumber=void 0):(S.type=W.CONTEXT,S.oldNumber=l++,S.newNumber=a++),s.lines.push(S)}let ge={from:-1,until:-1,found:!1};function de(y){if(y>=ge.from&&y<ge.until)return ge.found;` &&
             `let S=y+1,w=!1;for(;S<j.length-3&&!Rn(j[S]);){if(j[S].startsWith(d)&&j[S+1].startsWith(u)&&j[S+2].startsWith(b)){w=!0;break}S++}return ge={from:y,until:S,found:w},w}return j.forEach((y,S)=>{if(A&&jn.t` &&
             `est(y)){O(),fe(),ee=!1;return}if(ee)return;if(A&&y==="-- "&&e?.isGitDiff&&(!s||o===0&&f===0)){ee=!0;return}if(y.startsWith("\\ ")){let be=s?.lines,Je=be?.[be.length-1];Je&&Je.content===me[S-1]&&(Je.no` &&
             `Newline=y);return}if(!y||y.startsWith("*"))return;let w,V=j[S-1],G=j[S+1],se=j[S+2];if(Rn(y)){if(J(),(w=In(y))?(c=ne(w[0],n.srcPrefix),p=ne(w[1],n.dstPrefix)):(w=B.exec(y))&&(c=p=ve(w[1])),e===null)th` &&
             `row new Error("Where is my file !!!");e.isGitDiff=!0;return}if(y.startsWith("Binary files")&&!e?.isGitDiff){if(J(),((w=Qe(y,!0))||(w=On(y)))&&(c=ne(w[0],n.srcPrefix),p=ne(w[1],n.dstPrefix)),e===null)t` &&
             `hrow new Error("Where is my file !!!");e.isBinary=!0,_("Binary file");return}if((!e||!e.isGitDiff&&e&&y.startsWith(d)&&G.startsWith(u)&&se.startsWith(b))&&J(),!e?.isTooBig){if(e&&(typeof n.diffMaxChan` &&
             `ges=="number"&&e.addedLines+e.deletedLines>n.diffMaxChanges||typeof n.diffMaxLineLength=="number"&&y.length>n.diffMaxLineLength)){e.isTooBig=!0,e.addedLines=0,e.deletedLines=0,e.blocks=[],s=null;let b` &&
             `e=typeof n.diffTooBigMessage=="function"?n.diffTooBigMessage(i.length,e):"Diff too big to be displayed";_(be);return}if(y.startsWith(d)&&G.startsWith(u)||y.startsWith(u)&&V.startsWith(d)){if(e&&!e.old` &&
             `Name&&y.startsWith("--- ")&&(w=Vn(y,e.isGitDiff,n.srcPrefix))){e.oldName=w,e.language=An(e.oldName,e.language);return}if(e&&!e.newName&&y.startsWith("+++ ")&&(w=Vn(y,e.isGitDiff,n.dstPrefix))){e.newNa` &&
             `me=w,e.language=An(e.newName,e.language);return}}if(e&&(y.startsWith(b)||e.isGitDiff&&e.oldName&&e.newName&&!s)){_(y);return}if(s&&(y.startsWith("+")||y.startsWith("-")||y.startsWith(" "))){We(me[S]);` &&
             `return}if(e===null)throw new Error("Where is my file !!!");(w=g.exec(y))?e.oldMode=w[1]:(w=C.exec(y))?e.newMode=w[1]:(w=H.exec(y))?(e.deletedFileMode=w[1],e.isDeleted=!0):(w=v.exec(y))?(e.newFileMode=` &&
             `w[1],e.isNew=!0):(w=N.exec(y))?(de(S)||(e.oldName=ve(w[1])),e.isCopy=!0):(w=L.exec(y))?(de(S)||(e.newName=ve(w[1])),e.isCopy=!0):(w=F.exec(y))?(de(S)||(e.oldName=ve(w[1])),e.isRename=!0):(w=q.exec(y))` &&
             `?(de(S)||(e.newName=ve(w[1])),e.isRename=!0):(w=Qe(y,!1))?(e.isBinary=!0,e.oldName=ne(w[0],n.srcPrefix),e.newName=ne(w[1],n.dstPrefix),_("Binary file")):y==="Binary files differ"?(e.isBinary=!0,_("Bin` &&
             `ary file")):E.test(y)?(e.isBinary=!0,_(y)):(w=h.exec(y))?e.unchangedPercentage=parseInt(w[1],10):(w=m.exec(y))?e.changedPercentage=parseInt(w[1],10):(w=x.exec(y))?(e.checksumBefore=w[1],e.checksumAfte` &&
             `r=w[2],w[3]&&(e.mode=w[3])):(w=X.exec(y))?(e.checksumBefore=[w[1],w[2]],e.checksumAfter=w[3]):(w=oe.exec(y))?(e.oldMode=[w[1],w[2]],e.newMode=w[3]):(w=I.exec(y))?(e.newFileMode=w[1],e.isNew=!0):(w=ae.` &&
             `exec(y))&&(e.deletedFileMode=w[1],e.isDeleted=!0)}}),O(),fe(),i}var Y=class{diff(n,i,e={}){let s;typeof e=="function"?(s=e,e={}):"callback"in e&&(s=e.callback);let l=this.castInput(n,e),r=this.castInp` &&
             `ut(i,e),a=this.removeEmpty(this.tokenize(l,e)),o=this.removeEmpty(this.tokenize(r,e));return this.diffWithOptionsObj(a,o,e,s)}diffWithOptionsObj(n,i,e,s){var l;let r=v=>{if(v=this.postProcess(v,e),s){` &&
             `setTimeout(function(){s(v)},0);return}else return v},a=i.length,o=n.length,f=1,c=a+o;e.maxEditLength!=null&&(c=Math.min(c,e.maxEditLength));let p=(l=e.timeout)!==null&&l!==void 0?l:1/0,d=Date.now()+p,` &&
             `u=[{oldPos:-1,lastComponent:void 0}],b=this.extractCommon(u[0],i,n,0,e);if(u[0].oldPos+1>=o&&b+1>=a)return r(this.buildValues(u[0].lastComponent,i,n));let g=-1/0,C=1/0,H=()=>{for(let v=Math.max(g,-f);` &&
             `v<=Math.min(C,f);v+=2){let N,L=u[v-1],F=u[v+1];L&&(u[v-1]=void 0);let q=!1;if(F){let m=F.oldPos-v;q=F&&0<=m&&m<a}let h=L&&L.oldPos+1<o;if(!q&&!h){u[v]=void 0;continue}if(!h||q&&L.oldPos<F.oldPos?N=thi` &&
             `s.addToPath(F,!0,!1,0,e):N=this.addToPath(L,!1,!0,1,e),b=this.extractCommon(N,i,n,v,e),N.oldPos+1>=o&&b+1>=a)return r(this.buildValues(N.lastComponent,i,n))||!0;u[v]=N,N.oldPos+1>=o&&(C=Math.min(C,v-1` &&
             `)),b+1>=a&&(g=Math.max(g,v+1))}f++};if(s)(function v(){setTimeout(function(){if(f>c||Date.now()>d)return s(void 0);H()||v()},0)})();else for(;f<=c&&Date.now()<=d;){let v=H();if(v)return v}}addToPath(n` &&
             `,i,e,s,l){let r=n.lastComponent;return r&&!l.oneChangePerToken&&r.added===i&&r.removed===e?{oldPos:n.oldPos+s,lastComponent:{count:r.count+1,added:i,removed:e,previousComponent:r.previousComponent}}:{` &&
             `oldPos:n.oldPos+s,lastComponent:{count:1,added:i,removed:e,previousComponent:r}}}extractCommon(n,i,e,s,l){let r=i.length,a=e.length,o=n.oldPos,f=o-s,c=0;for(;f+1<r&&o+1<a&&this.equals(e[o+1],i[f+1],l)` &&
             `;)f++,o++,c++,l.oneChangePerToken&&(n.lastComponent={count:1,previousComponent:n.lastComponent,added:!1,removed:!1});return c&&!l.oneChangePerToken&&(n.lastComponent={count:c,previousComponent:n.lastC` &&
             `omponent,added:!1,removed:!1}),n.oldPos=o,f}equals(n,i,e){return e.comparator?e.comparator(n,i):n===i||!!e.ignoreCase&&n.toLowerCase()===i.toLowerCase()}removeEmpty(n){let i=[];for(let e=0;e<n.length;` &&
             `e++)n[e]&&i.push(n[e]);return i}castInput(n,i){return n}tokenize(n,i){return Array.from(n)}join(n){return n.join("")}postProcess(n,i){return n}get useLongestToken(){return!1}buildValues(n,i,e){let s=[` &&
             `],l;for(;n;)s.push(n),l=n.previousComponent,delete n.previousComponent,n=l;s.reverse();let r=s.length,a=0,o=0,f=0;for(;a<r;a++){let c=s[a];if(c.removed)c.value=this.join(e.slice(f,f+c.count)),f+=c.cou` &&
             `nt;else{if(!c.added&&this.useLongestToken){let p=i.slice(o,o+c.count);p=p.map(function(d,u){let b=e[f+u];return b.length>d.length?b:d}),c.value=this.join(p)}else c.value=this.join(i.slice(o,o+c.count)` &&
             `);o+=c.count,c.added||(f+=c.count)}}return s}};var Ke=class extends Y{},$n=new Ke;function en(t,n,i){return $n.diff(t,n,i)}function nn(t,n){let i;for(i=0;i<t.length&&i<n.length;i++)if(t[i]!=n[i])retur` &&
             `n t.slice(0,i);return t.slice(0,i)}function tn(t,n){let i;if(!t||!n||t[t.length-1]!=n[n.length-1])return"";for(i=0;i<t.length&&i<n.length;i++)if(t[t.length-(i+1)]!=n[n.length-(i+1)])return t.slice(-i)` &&
             `;return t.slice(-i)}function ke(t,n,i){if(t.slice(0,n.length)!=n)throw Error(``string ${JSON.stringify(t)} doesn't start with prefix ${JSON.stringify(n)}; this is a bug``);return i+t.slice(n.length)}f` &&
             `unction Ae(t,n,i){if(!n)return t+i;if(t.slice(-n.length)!=n)throw Error(``string ${JSON.stringify(t)} doesn't end with suffix ${JSON.stringify(n)}; this is a bug``);return t.slice(0,-n.length)+i}funct` &&
             `ion we(t,n){return ke(t,n,"")}function Ee(t,n){return Ae(t,n,"")}function sn(t,n){return n.slice(0,Ft(t,n))}function Ft(t,n){let i=0;t.length>n.length&&(i=t.length-n.length);let e=n.length;t.length<n.` &&
             `length&&(e=t.length);let s=Array(e),l=0;s[0]=0;for(let r=1;r<e;r++){for(n[r]==n[l]?s[r]=s[l]:s[r]=l;l>0&&n[r]!=n[l];)l=s[l];n[r]==n[l]&&l++}l=0;for(let r=i;r<t.length;r++){for(;l>0&&t[r]!=n[l];)l=s[l]` &&
             `;t[r]==n[l]&&l++}return l}function rn(t,n){let i=[];for(let e of Array.from(n.segment(t))){let s=e.segment;i.length&&/\s/.test(i[i.length-1])&&/\s/.test(s)?i[i.length-1]+=s:i.push(s)}return i}function` &&
             ` Be(t,n){if(n)return xe(t,n)[1];let i;for(i=t.length-1;i>=0&&t[i].match(/\s/);i--);return t.substring(i+1)}function ue(t,n){if(n)return xe(t,n)[0];let i=t.match(/^\s*/);return i?i[0]:""}function xe(t,` &&
             `n){if(!n)return[ue(t),Be(t)];if(n.resolvedOptions().granularity!="word")throw new Error('The segmenter passed must have a granularity of "word"');let i=rn(t,n),e=i[0],s=i[i.length-1],l=/\s/.test(e)?e:` &&
             `"",r=/\s/.test(s)?s:"";return[l,r]}var Re="a-zA-Z0-9_\\u{AD}\\u{C0}-\\u{D6}\\u{D8}-\\u{F6}\\u{F8}-\\u{2C6}\\u{2C8}-\\u{2D7}\\u{2DE}-\\u{2FF}\\u{1E00}-\\u{1EFF}",Ht=new RegExp(``[${Re}]+|\\s+|[^${Re}]` &&
             ```,"ug"),ln=class extends Y{equals(n,i,e){return e.ignoreCase&&(n=n.toLowerCase(),i=i.toLowerCase()),n.trim()===i.trim()}tokenize(n,i={}){let e;if(i.intlSegmenter){let r=i.intlSegmenter;if(r.resolvedO` &&
             `ptions().granularity!="word")throw new Error('The segmenter passed must have a granularity of "word"');e=rn(n,r)}else e=n.match(Ht)||[];let s=[],l=null;return e.forEach(r=>{/\s/.test(r)?l==null?s.push` &&
             `(r):s.push(s.pop()+r):l!=null&&/\s/.test(l)?s[s.length-1]==l?s.push(s.pop()+r):s.push(l+r):s.push(r),l=r}),s}join(n){return n.map((i,e)=>e==0?i:i.replace(/^\s+/,"")).join("")}postProcess(n,i){if(!n||i` &&
             `.oneChangePerToken)return n;let e=null,s=null,l=null;return n.forEach(r=>{r.added?s=r:r.removed?l=r:((s||l)&&Xn(e,l,s,r,i.intlSegmenter),e=r,s=null,l=null)}),(s||l)&&Xn(e,l,s,null,i.intlSegmenter),n}}` &&
             `,Dt=new ln;function Xn(t,n,i,e,s){if(n&&i){let[l,r]=xe(n.value,s),[a,o]=xe(i.value,s);if(t){let f=nn(l,a);t.value=Ae(t.value,a,f),n.value=we(n.value,f),i.value=we(i.value,f)}if(e){let f=tn(r,o);e.valu` &&
             `e=ke(e.value,o,f),n.value=Ee(n.value,f),i.value=Ee(i.value,f)}}else if(i){if(t){let l=ue(i.value,s);i.value=i.value.substring(l.length)}if(e){let l=ue(e.value,s);e.value=e.value.substring(l.length)}}e` &&
             `lse if(t&&e){let l=ue(e.value,s),[r,a]=xe(n.value,s),o=nn(l,r);n.value=we(n.value,o);let f=tn(we(l,o),a);n.value=Ee(n.value,f),e.value=ke(e.value,l,f),t.value=Ae(t.value,l,l.slice(0,l.length-f.length)` &&
             `)}else if(e){let l=ue(e.value,s),r=Be(n.value,s),a=sn(r,l);n.value=Ee(n.value,a)}else if(t){let l=Be(t.value,s),r=ue(n.value,s),a=sn(l,r);n.value=we(n.value,a)}}var on=class extends Y{tokenize(n){let ` &&
             `i=new RegExp(``(\\r?\\n)|[${Re}]+|[^\\S\\n\\r]+|[^${Re}]``,"ug");return n.match(i)||[]}},qn=new on;function an(t,n,i){return qn.diff(t,n,i)}var fn=class extends Y{constructor(){super(...arguments),thi` &&
             `s.tokenize=Pt}equals(n,i,e){return e.ignoreWhitespace?((!e.newlineIsToken||!n.includes(``\n``))&&(n=n.trim()),(!e.newlineIsToken||!i.includes(``\n``))&&(i=i.trim())):e.ignoreNewlineAtEof&&!e.newlineIs` &&
             `Token&&(n.endsWith(``\n``)&&(n=n.slice(0,-1)),i.endsWith(``\n``)&&(i=i.slice(0,-1))),super.equals(n,i,e)}},It=new fn;function dn(t,n,i){return It.diff(t,n,i)}function Pt(t,n){n.stripTrailingCr&&(t=t.r` &&
             `eplace(/\r\n/g,``\n``));let i=[],e=t.split(/(\n|\r\n)/);e[e.length-1]||e.pop();for(let s=0;s<e.length;s++){let l=e[s];s%2&&!n.newlineIsToken?i[i.length-1]+=l:i.push(l)}return i}function Ot(t){for(let ` &&
             `n=0;n<t.length;n++)if(t[n]<" "||t[n]>"~"||t[n]==='"'||t[n]==="\\")return!0;return!1}function re(t){if(!Ot(t))return t;let n='"',i=(new TextEncoder).encode(t),e=0;for(;e<i.length;){let s=i[e];s===7?n+=` &&
             `"\\a":s===8?n+="\\b":s===9?n+="\\t":s===10?n+="\\n":s===11?n+="\\v":s===12?n+="\\f":s===13?n+="\\r":s===34?n+='\\"':s===92?n+="\\\\":s>=32&&s<=126?n+=String.fromCharCode(s):n+="\\"+s.toString(8).padSt` &&
             `art(3,"0"),e++}return n+='"',n}var cn={includeIndex:!0,includeUnderline:!0,includeFileHeaders:!0};function un(t,n,i,e,s,l,r){let a;r?typeof r=="function"?a={callback:r}:a=r:a={},typeof a.context>"u"&&` &&
             `(a.context=4);let o=a.context;if(a.newlineIsToken)throw new Error("newlineIsToken may not be used with patch-generation functions, only with diffing functions");if(a.callback){let{callback:c}=a;dn(i,e` &&
             `,Object.assign(Object.assign({},a),{callback:p=>{let d=f(p);c(d)}}))}else return f(dn(i,e,a));function f(c){if(!c)return;c.push({value:"",lines:[]});function p(v){return v.map(function(N){return" "+N}` &&
             `)}let d=[],u=0,b=0,g=[],C=1,H=1;for(let v=0;v<c.length;v++){let N=c[v],L=N.lines||Wt(N.value);if(N.lines=L,N.added||N.removed){if(!u){let F=c[v-1];u=C,b=H,F&&(g=o>0?p(F.lines.slice(-o)):[],u-=g.length` &&
             `,b-=g.length)}for(let F of L)g.push((N.added?"+":"-")+F);N.added?H+=L.length:C+=L.length}else{if(u)if(L.length<=o*2&&v<c.length-2)for(let F of p(L))g.push(F);else{let F=Math.min(L.length,o);for(let h ` &&
             `of p(L.slice(0,F)))g.push(h);let q={oldStart:u,oldLines:C-u+F,newStart:b,newLines:H-b+F,lines:g};d.push(q),u=0,b=0,g=[]}C+=L.length,H+=L.length}}for(let v of d)for(let N=0;N<v.lines.length;N++)v.lines` &&
             `[N].endsWith(``\n``)?v.lines[N]=v.lines[N].slice(0,-1):(v.lines.splice(N+1,0,"\\ No newline at end of file"),N++);return{oldFileName:t,newFileName:n,oldHeader:s,newHeader:l,hunks:d}}}function je(t,n){` &&
             `var i,e,s,l,r,a;if(n||(n=cn),Array.isArray(t)){if(t.length>1&&!n.includeFileHeaders&&!t.every(c=>c.isGit))throw new Error("Cannot omit file headers on a multi-file patch. (The result would be unparsea` &&
             `ble; how would a tool trying to apply the patch know which changes are to which file?)");return t.map(c=>je(c,n)).join(``\n``)}let o=[];if(t.isGit){if(n=cn,!t.oldFileName)throw new Error("oldFileName ` &&
             `must be specified for Git patches");if(!t.newFileName)throw new Error("newFileName must be specified for Git patches");let c=t.oldFileName,p=t.newFileName;t.isCreate&&c==="/dev/null"?c=p.replace(/^b\/` &&
             `/,"a/"):t.isDelete&&p==="/dev/null"&&(p=c.replace(/^a\//,"b/")),o.push("diff --git "+re(c)+" "+re(p)),t.isDelete&&o.push("deleted file mode "+((i=t.oldMode)!==null&&i!==void 0?i:"100644")),t.isCreate&` &&
             `&o.push("new file mode "+((e=t.newMode)!==null&&e!==void 0?e:"100644")),t.oldMode&&t.newMode&&!t.isDelete&&!t.isCreate&&(o.push("old mode "+t.oldMode),o.push("new mode "+t.newMode)),t.isRename&&(o.pus` &&
             `h("rename from "+re(((s=t.oldFileName)!==null&&s!==void 0?s:"").replace(/^a\//,""))),o.push("rename to "+re(((l=t.newFileName)!==null&&l!==void 0?l:"").replace(/^b\//,"")))),t.isCopy&&(o.push("copy fr` &&
             `om "+re(((r=t.oldFileName)!==null&&r!==void 0?r:"").replace(/^a\//,""))),o.push("copy to "+re(((a=t.newFileName)!==null&&a!==void 0?a:"").replace(/^b\//,""))))}else n.includeIndex&&t.oldFileName==t.ne` &&
             `wFileName&&t.oldFileName!==void 0&&o.push("Index: "+t.oldFileName),n.includeUnderline&&o.push("===================================================================");let f=t.hunks.length>0;n.includeFil` &&
             `eHeaders&&t.oldFileName!==void 0&&t.newFileName!==void 0&&(!t.isGit||f)&&(o.push("--- "+re(t.oldFileName)+(t.oldHeader?"\t"+t.oldHeader:"")),o.push("+++ "+re(t.newFileName)+(t.newHeader?"\t"+t.newHead` &&
             `er:"")));for(let c=0;c<t.hunks.length;c++){let p=t.hunks[c],d=p.oldLines===0?p.oldStart-1:p.oldStart,u=p.newLines===0?p.newStart-1:p.newStart;o.push("@@ -"+d+","+p.oldLines+" +"+u+","+p.newLines+" @@"` &&
             `);for(let b of p.lines)o.push(b)}return o.join(``\n``)+``\n``}function hn(t,n,i,e,s,l,r){if(typeof r=="function"&&(r={callback:r}),r?.callback){let{callback:a}=r;un(t,n,i,e,s,l,Object.assign(Object.as` &&
             `sign({},r),{callback:o=>{a(o?je(o,r.headerOptions):void 0)}}))}else{let a=un(t,n,i,e,s,l,r);return a?je(a,r?.headerOptions):void 0}}function Wt(t){let n=t.endsWith(``\n``),i=t.split(``\n``).map(e=>e+`.
    result = result &&
             ```\n``);return n?i.pop():i.push(i.pop().slice(0,-1)),i}var Ut=["-","[","]","/","{","}","(",")","*","+","?",".","\\","^","$","|"],Mi=RegExp("["+Ut.join("\\")+"]","g");function pn(t){return t&&t.replace` &&
             `(/\\/g,"/")}function Jn(t){let n,i,e,s=0;for(n=0,e=t.length;n<e;n++)i=t.charCodeAt(n),s=(s<<5)-s+i,s|=0;return s}function ze(t){let n=t.length,i=-1/0;for(let e=0;e<n;e++)i=Math.max(i,t[e]);return i}fu` &&
             `nction kt(t,n){if(t.length===0)return n.length;if(n.length===0)return t.length;let i=[],e;for(e=0;e<=n.length;e++)i[e]=[e];let s;for(s=0;s<=t.length;s++)i[0][s]=s;for(e=1;e<=n.length;e++)for(s=1;s<=t.` &&
             `length;s++)n.charAt(e-1)===t.charAt(s-1)?i[e][s]=i[e-1][s-1]:i[e][s]=Math.min(i[e-1][s-1]+1,Math.min(i[e][s-1]+1,i[e-1][s]+1));return i[n.length][t.length]}function ye(t){return(n,i)=>{let e=t(n).trim` &&
             `(),s=t(i).trim();return kt(e,s)/(e.length+s.length)}}function Ce(t){function n(e,s,l=new Map){let r=1/0,a;for(let o=0;o<e.length;++o)for(let f=0;f<s.length;++f){let c=JSON.stringify([e[o],s[f]]),p;l.h` &&
             `as(c)&&(p=l.get(c))||(p=t(e[o],s[f]),l.set(c,p)),p<r&&(r=p,a={indexA:o,indexB:f,score:r})}return a}function i(e,s,l=0,r=new Map){let a=n(e,s,r);if(!a||e.length+s.length<3)return[[e,s]];let o=e.slice(0` &&
             `,a.indexA),f=s.slice(0,a.indexB),c=[e[a.indexA]],p=[s[a.indexB]],d=a.indexA+1,u=a.indexB+1,b=e.slice(d),g=s.slice(u),C=i(o,f,l+1,r),H=i(c,p,l+1,r),v=i(b,g,l+1,r),N=H;return(a.indexA>0||a.indexB>0)&&(N` &&
             `=C.concat(N)),(e.length>d||s.length>u)&&(N=N.concat(v)),N}return i}var z={INSERTS:"d2h-ins",DELETES:"d2h-del",CONTEXT:"d2h-cntx",INFO:"d2h-info",INSERT_CHANGES:"d2h-ins d2h-change",DELETE_CHANGES:"d2h` &&
             `-del d2h-change"},he={matching:Un.NONE,matchWordsThreshold:.25,maxLineLengthHighlight:1e4,maxEditLengthHighlight:1e3,highlightBudget:void 0,diffStyle:kn.WORD,colorScheme:ce.LIGHT,wrapLines:!1,showInvi` &&
             `sibles:!1},Q="/",Zn=ye(t=>t.value),At=Ce(Zn);function gn(t){return t==="/dev/null"||t==="dev/null"}function Bt(t){return t.replace(/(<ins[^>]*>([\s\S]*?)<\/ins>)/g,"")}function Rt(t){return t.replace(` &&
             `/(<del[^>]*>([\s\S]*?)<\/del>)/g,"")}function Ne(t){switch(t){case W.CONTEXT:return z.CONTEXT;case W.INSERT:return z.INSERTS;case W.DELETE:return z.DELETES}}function Se(t){switch(t){case ce.DARK:retur` &&
             `n"d2h-dark-color-scheme";case ce.AUTO:return"d2h-auto-color-scheme";case ce.LIGHT:default:return"d2h-light-color-scheme"}}function jt(t){return t?2:1}var zt={"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&qu` &&
             `ot;","'":"&#x27;","/":"&#x2F;"},_t=/[&<>"'/]/,Vt=/[&<>"'/]/g;function Z(t){return _t.test(t)?t.replace(Vt,n=>zt[n]):t}var Gt=/[\u0000-\u0008\u000a-\u001f\u007f]/g,$t=9216,Xt="\u2421";function qt(t){re` &&
             `turn t.replace(Gt,n=>{let i=n.charCodeAt(0);return``<span class="d2h-invisible">${i===127?Xt:String.fromCharCode($t+i)}</span>``})}function _e(t,n){return n?qt(t):t.includes("\r")?t.replace(/\r/g,"").` &&
             `replace(/<(ins|del)[^>]*><\/\1>/g,""):t}function Fe(t){return Object.assign(Object.assign({},$(t,!1)),{type:z.CONTEXT})}function $(t,n,i=!0){let e=jt(n);return{prefix:t.substring(0,e),content:i?Z(t.su` &&
             `bstring(e)):t.substring(e)}}function pe(t){let n=pn(t.oldName),i=pn(t.newName);if(n!==i&&!gn(n)&&!gn(i)){let e=[],s=[],l=n.split(Q),r=i.split(Q),a=l.length,o=r.length,f=0,c=a-1,p=o-1;for(;f<c&&f<p&&l[` &&
             `f]===r[f];)e.push(r[f]),f+=1;for(;c>f&&p>f&&l[c]===r[p];)s.unshift(r[p]),c-=1,p-=1;let d=e.join(Q),u=s.join(Q),b=l.slice(f,c+1).join(Q),g=r.slice(f,p+1).join(Q);return d.length&&u.length?d+Q+"{"+b+" \` &&
             `u2192 "+g+"}"+Q+u:d.length?d+Q+"{"+b+" \u2192 "+g+"}":u.length?"{"+b+" \u2192 "+g+"}"+Q+u:n+" \u2192 "+i}else return gn(i)?n:i}function Te(t){return``d2h-${Jn(pe(t)).toString().slice(-6)}``}function L` &&
             `e(t){let n="file-changed";return t.isRename||t.isCopy?n="file-renamed":t.isNew?n="file-added":t.isDeleted?n="file-deleted":t.newName!==t.oldName&&(n="file-renamed"),n}var Jt=1e7,Yt=100;function Ve(t,n` &&
             `={}){if(n.highlightBudget!==void 0)return{remaining:n.highlightBudget};let i=0;return t.forEach(e=>e.blocks.forEach(s=>s.lines.forEach(l=>i+=l.content.length+1))),{remaining:Math.max(Jt,Yt*i)}}functio` &&
             `n Yn(t,n){return{oldLine:{prefix:t.prefix,content:Z(t.content)},newLine:{prefix:n.prefix,content:Z(n.content)}}}function Qt(t,n,i,e,s){let l={maxEditLength:e},r=i==="char"?en(t,n,l):an(t,n,l);if(r===v` &&
             `oid 0){s.remaining-=(t.length+n.length)*e;return}let a=0,o=0;return r.forEach(f=>{var c;let p=(c=f.count)!==null&&c!==void 0?c:0;a+=f.added||f.removed?p:2*p,(f.added||f.removed)&&(o+=p)}),s.remaining-` &&
             `=a*o,r}var Zt=2500,Qn=t=>t.reduce((n,i)=>n+i.value.length,0);function Kt(t,n,i){let e=t.filter(o=>o.removed),s=t.filter(o=>o.added),l=2*Qn(s)*Qn(e);if(Number.isFinite(i.remaining)&&s.length*e.length>Z` &&
             `t||l>i.remaining)return[];i.remaining-=l;let a=[];return At(s,e).forEach(o=>{o[0].length===1&&o[1].length===1&&Zn(o[0][0],o[1][0])<n&&(a.push(o[0][0]),a.push(o[1][0]))}),a}function Ge(t,n,i,e=0){retur` &&
             `n i?.isTooBig&&typeof n.diffTooBigMessage=="function"?n.diffTooBigMessage(e,i):Z(t)}function $e(t,n,i,e={},s={remaining:1/0}){let{matching:l,maxLineLengthHighlight:r,maxEditLengthHighlight:a,matchWord` &&
             `sThreshold:o,diffStyle:f}=Object.assign(Object.assign({},he),e),c=$(t,i,!1),p=$(n,i,!1);if(c.content.length>r||p.content.length>r||s.remaining<=0)return Yn(c,p);let d=Qt(c.content,p.content,f,a,s);if(` &&
             `d===void 0)return Yn(c,p);let u=[];f==="word"&&l==="words"&&u.push(...Kt(d,o,s));let b=d.reduce((g,C)=>{let H=C.added?"ins":C.removed?"del":null,v=u.indexOf(C)>-1?' class="d2h-change"':"",N=Z(C.value)` &&
             `;return H!==null?``${g}<${H}${v}>${N}</${H}>``:``${g}${N}``},"");return{oldLine:{prefix:c.prefix,content:Bt(b)},newLine:{prefix:p.prefix,content:Rt(b)}}}var Kn="file-summary",ei="icon",ni={colorScheme` &&
             `:he.colorScheme},Xe=class{constructor(n,i={}){this.hoganUtils=n,this.config=Object.assign(Object.assign({},ni),i)}render(n){let i=n.map(e=>this.hoganUtils.render(Kn,"line",{fileHtmlId:Te(e),oldName:e.` &&
             `oldName,newName:e.newName,fileName:pe(e),deletedLines:"-"+e.deletedLines,addedLines:"+"+e.addedLines},{fileIcon:this.hoganUtils.template(ei,Le(e))})).join(``\n``);return this.hoganUtils.render(Kn,"wra` &&
             `pper",{colorScheme:Se(this.config.colorScheme),filesNumber:n.length,files:i})}};var vn=Object.assign(Object.assign({},he),{renderNothingWhenEmpty:!1,matchingMaxComparisons:2500,maxLineSizeInBlockForCo` &&
             `mparison:200}),He="generic",et="line-by-line",ti="icon",ii="tag",De=class{constructor(n,i={}){this.highlightBudget={remaining:1/0},this.hoganUtils=n,this.config=Object.assign(Object.assign({},vn),i)}r` &&
             `ender(n){this.highlightBudget=Ve(n,this.config);let i=n.map((e,s)=>{let l;return e.blocks.length?l=this.generateFileHtml(e,s):l=this.generateEmptyDiff(),this.makeFileDiffHtml(e,l)}).join(``\n``);retur` &&
             `n this.highlightBudget={remaining:1/0},this.hoganUtils.render(He,"wrapper",{colorScheme:Se(this.config.colorScheme),content:i})}makeFileDiffHtml(n,i){if(this.config.renderNothingWhenEmpty&&Array.isArr` &&
             `ay(n.blocks)&&n.blocks.length===0)return"";let e=this.hoganUtils.template(et,"file-diff"),s=this.hoganUtils.template(He,"file-path"),l=this.hoganUtils.template(ti,"file"),r=this.hoganUtils.template(ii` &&
             `,Le(n));return e.render(Object.assign(Object.assign({file:n,fileHtmlId:Te(n),diffs:i},this.config.wrapLines===!0?{wrapLines:!0}:{}),{filePath:s.render({fileDiffName:pe(n)},{fileIcon:l,fileTag:r})}))}g` &&
             `enerateEmptyDiff(){return this.hoganUtils.render(He,"empty-diff",{contentClass:"d2h-code-line",CSSLineClass:z})}generateFileHtml(n,i=0){let e=Ce(ye(s=>$(s.content,n.isCombined).content));return n.bloc` &&
             `ks.map(s=>{let l=this.hoganUtils.render(He,"block-header",{CSSLineClass:z,blockHeader:Ge(s.header,this.config,n,i),lineClass:"d2h-code-linenumber",contentClass:"d2h-code-line"});return this.applyLineG` &&
             `roupping(s).forEach(([r,a,o])=>{if(a.length&&o.length&&!r.length)this.applyRematchMatching(a,o,e).map(([f,c])=>{let{left:p,right:d}=this.processChangedLines(n,n.isCombined,f,c);l+=p,l+=d});else if(r.l` &&
             `ength)r.forEach(f=>{let{prefix:c,content:p}=$(f.content,n.isCombined);l+=this.generateSingleLineHtml(n,{type:z.CONTEXT,prefix:c,content:p,oldNumber:f.oldNumber,newNumber:f.newNumber}),l+=this.generate` &&
             `NoNewlineHtml(n,f.noNewline)});else if(a.length||o.length){let{left:f,right:c}=this.processChangedLines(n,n.isCombined,a,o);l+=f,l+=c}else console.error("Unknown state reached while processing groups ` &&
             `of lines",r,a,o)}),l}).join(``\n``)}applyLineGroupping(n){let i=[],e=[],s=[];for(let l=0;l<n.lines.length;l++){let r=n.lines[l];(r.type!==W.INSERT&&s.length||r.type===W.CONTEXT&&e.length>0)&&(i.push([` &&
             `[],e,s]),e=[],s=[]),r.type===W.CONTEXT?i.push([[r],[],[]]):r.type===W.INSERT&&e.length===0?i.push([[],[],[r]]):r.type===W.INSERT&&e.length>0?s.push(r):r.type===W.DELETE&&e.push(r)}return(e.length||s.l` &&
             `ength)&&i.push([[],e,s]),i}applyRematchMatching(n,i,e){let s=n.length*i.length,l=ze(n.concat(i).map(a=>a.content.length));return s<this.config.matchingMaxComparisons&&l<this.config.maxLineSizeInBlockF` &&
             `orComparison&&(this.config.matching==="lines"||this.config.matching==="words")?e(n,i):[[n,i]]}processChangedLines(n,i,e,s){let l={right:"",left:""},r=Math.max(e.length,s.length);for(let a=0;a<r;a++){l` &&
             `et o=e[a],f=s[a],c=o!==void 0&&f!==void 0?$e(o.content,f.content,i,this.config,this.highlightBudget):void 0,p=o!==void 0&&o.oldNumber!==void 0?Object.assign(Object.assign({},c!==void 0?{prefix:c.oldLi` &&
             `ne.prefix,content:c.oldLine.content,type:z.DELETE_CHANGES}:Object.assign(Object.assign({},$(o.content,i)),{type:Ne(o.type)})),{oldNumber:o.oldNumber,newNumber:o.newNumber}):void 0,d=f!==void 0&&f.newN` &&
             `umber!==void 0?Object.assign(Object.assign({},c!==void 0?{prefix:c.newLine.prefix,content:c.newLine.content,type:z.INSERT_CHANGES}:Object.assign(Object.assign({},$(f.content,i)),{type:Ne(f.type)})),{o` &&
             `ldNumber:f.oldNumber,newNumber:f.newNumber}):void 0,{left:u,right:b}=this.generateLineHtml(n,p,d);l.left+=u+this.generateNoNewlineHtml(n,o?.noNewline),l.right+=b+this.generateNoNewlineHtml(n,f?.noNewl` &&
             `ine)}return l}generateNoNewlineHtml(n,i){return i===void 0?"":this.generateSingleLineHtml(n,Fe(i))}generateLineHtml(n,i,e){return{left:this.generateSingleLineHtml(n,i),right:this.generateSingleLineHtm` &&
             `l(n,e)}}generateSingleLineHtml(n,i){if(i===void 0)return"";let e=this.hoganUtils.render(et,"numbers",{oldNumber:i.oldNumber||"",newNumber:i.newNumber||""});return this.hoganUtils.render(He,"line",{typ` &&
             `e:i.type,lineClass:"d2h-code-linenumber",contentClass:"d2h-code-line",prefix:i.prefix===" "?"&nbsp;":Z(i.prefix),content:_e(i.content,this.config.showInvisibles),lineNumber:e,line:i,file:n})}};var xn=` &&
             `Object.assign(Object.assign({},he),{renderNothingWhenEmpty:!1,matchingMaxComparisons:2500,maxLineSizeInBlockForComparison:200}),Ie="generic",wn="side-by-side",si="icon",ri="tag",Pe=class{constructor(n` &&
             `,i={}){this.highlightBudget={remaining:1/0},this.hoganUtils=n,this.config=Object.assign(Object.assign({},xn),i)}render(n){this.highlightBudget=Ve(n,this.config);let i=n.map((e,s)=>{let l;return e.bloc` &&
             `ks.length?l=this.generateFileHtml(e,s):l=this.generateEmptyDiff(),this.makeFileDiffHtml(e,l)}).join(``\n``);return this.highlightBudget={remaining:1/0},this.hoganUtils.render(Ie,"wrapper",{colorScheme` &&
             `:Se(this.config.colorScheme),content:i})}makeFileDiffHtml(n,i){if(this.config.renderNothingWhenEmpty&&Array.isArray(n.blocks)&&n.blocks.length===0)return"";let e=this.hoganUtils.template(wn,this.confi` &&
             `g.wrapLines===!0?"wrapped-file-diff":"file-diff"),s=this.hoganUtils.template(Ie,"file-path"),l=this.hoganUtils.template(si,"file"),r=this.hoganUtils.template(ri,Le(n));return e.render({file:n,fileHtml` &&
             `Id:Te(n),diffs:i,filePath:s.render({fileDiffName:pe(n)},{fileIcon:l,fileTag:r})})}generateEmptyDiff(){return this.config.wrapLines===!0?{left:this.generateWrappedInfoHtml("File without changes"),right` &&
             `:""}:{right:"",left:this.hoganUtils.render(Ie,"empty-diff",{contentClass:"d2h-code-side-line",CSSLineClass:z})}}generateFileHtml(n,i=0){let e=Ce(ye(s=>$(s.content,n.isCombined).content));return n.bloc` &&
             `ks.map(s=>{let l={left:this.makeHeaderHtml(s.header,n,i),right:this.config.wrapLines===!0?"":this.makeHeaderHtml("")};return this.applyLineGroupping(s).forEach(([r,a,o])=>{if(a.length&&o.length&&!r.le` &&
             `ngth)this.applyRematchMatching(a,o,e).map(([f,c])=>{let{left:p,right:d}=this.processChangedLines(n.isCombined,f,c);l.left+=p,l.right+=d});else if(r.length)r.forEach(f=>{let{prefix:c,content:p}=$(f.con` &&
             `tent,n.isCombined),{left:d,right:u}=this.generateLineHtml({type:z.CONTEXT,prefix:c,content:p,number:f.oldNumber},{type:z.CONTEXT,prefix:c,content:p,number:f.newNumber});l.left+=d,l.right+=u,this.appen` &&
             `dNoNewlineHtml(l,f.noNewline,f.noNewline)});else if(a.length||o.length){let{left:f,right:c}=this.processChangedLines(n.isCombined,a,o);l.left+=f,l.right+=c}else console.error("Unknown state reached wh` &&
             `ile processing groups of lines",r,a,o)}),l}).reduce((s,l)=>({left:s.left+l.left,right:s.right+l.right}),{left:"",right:""})}applyLineGroupping(n){let i=[],e=[],s=[];for(let l=0;l<n.lines.length;l++){l` &&
             `et r=n.lines[l];(r.type!==W.INSERT&&s.length||r.type===W.CONTEXT&&e.length>0)&&(i.push([[],e,s]),e=[],s=[]),r.type===W.CONTEXT?i.push([[r],[],[]]):r.type===W.INSERT&&e.length===0?i.push([[],[],[r]]):r` &&
             `.type===W.INSERT&&e.length>0?s.push(r):r.type===W.DELETE&&e.push(r)}return(e.length||s.length)&&i.push([[],e,s]),i}applyRematchMatching(n,i,e){let s=n.length*i.length,l=ze(n.concat(i).map(a=>a.content` &&
             `.length));return s<this.config.matchingMaxComparisons&&l<this.config.maxLineSizeInBlockForComparison&&(this.config.matching==="lines"||this.config.matching==="words")?e(n,i):[[n,i]]}makeHeaderHtml(n,i` &&
             `,e=0){let s=Ge(n,this.config,i,e);return this.config.wrapLines===!0?this.generateWrappedInfoHtml(s):this.hoganUtils.render(Ie,"block-header",{CSSLineClass:z,blockHeader:s,lineClass:"d2h-code-side-line` &&
             `number",contentClass:"d2h-code-side-line"})}processChangedLines(n,i,e){let s={right:"",left:""},l=Math.max(i.length,e.length);for(let r=0;r<l;r++){let a=i[r],o=e[r],f=a!==void 0&&o!==void 0?$e(a.conte` &&
             `nt,o.content,n,this.config,this.highlightBudget):void 0,c=a!==void 0&&a.oldNumber!==void 0?Object.assign(Object.assign({},f!==void 0?{prefix:f.oldLine.prefix,content:f.oldLine.content,type:z.DELETE_CH` &&
             `ANGES}:Object.assign(Object.assign({},$(a.content,n)),{type:Ne(a.type)})),{number:a.oldNumber}):void 0,p=o!==void 0&&o.newNumber!==void 0?Object.assign(Object.assign({},f!==void 0?{prefix:f.newLine.pr` &&
             `efix,content:f.newLine.content,type:z.INSERT_CHANGES}:Object.assign(Object.assign({},$(o.content,n)),{type:Ne(o.type)})),{number:o.newNumber}):void 0,{left:d,right:u}=this.generateLineHtml(c,p);s.left` &&
             `+=d,s.right+=u,this.appendNoNewlineHtml(s,a?.noNewline,o?.noNewline)}return s}appendNoNewlineHtml(n,i,e){if(i===void 0&&e===void 0)return;let{left:s,right:l}=this.generateLineHtml(i===void 0?void 0:Fe` &&
             `(i),e===void 0?void 0:Fe(e));n.left+=s,n.right+=l}generateLineHtml(n,i){return this.config.wrapLines===!0?{left:this.generateWrappedLineHtml(n,i),right:""}:{left:this.generateSingleHtml(n),right:this.` &&
             `generateSingleHtml(i)}}generateSingleHtml(n){return this.hoganUtils.render(Ie,"line",this.lineTemplateData(n))}generateWrappedLineHtml(n,i){return this.hoganUtils.render(wn,"wrapped-line",{sides:[this` &&
             `.lineTemplateData(n),this.lineTemplateData(i)]})}generateWrappedInfoHtml(n){return this.hoganUtils.render(wn,"wrapped-info",{content:n})}lineTemplateData(n){var i;let e="d2h-code-side-linenumber",s="d` &&
             `2h-code-side-line",l=(i=n?.number)!==null&&i!==void 0?i:void 0;return{type:n?.type||``${z.CONTEXT} d2h-emptyplaceholder``,lineClass:n!==void 0?e:``${e} d2h-code-side-emptyplaceholder``,contentClass:n!` &&
             `==void 0?s:``${s} d2h-code-side-emptyplaceholder``,prefix:n?.prefix===" "?"&nbsp;":n&&Z(n.prefix),content:n!==void 0?_e(n.content,this.config.showInvisibles):void 0,lineNumber:l===void 0?void 0:Z(Stri` &&
             `ng(l))}}};var Sn=Ln(Nn());var M=Ln(Nn());var st=new Error("A template value is a function, which Hogan renders as a lambda");function rt(t){if(typeof t=="function")throw st;return t}function lt(t,n){r`.
    result = result &&
             `eturn n!==null&&typeof n=="object"?n[t]:void 0}function T(t,n){for(let i=t.length-1;i>=0;i--){let e=lt(n,t[i]);if(e!==void 0)return rt(e)}return""}function K(t,n){let i=T(t,n[0]);for(let e=1;e<n.lengt` &&
             `h;e++){let s=lt(n[e],i);i=s===void 0?"":rt(s)}return i}function le(t){return!(Array.isArray(t)&&t.length===0)&&!!t}function te(t,n){return le(t)?(n.push(typeof t=="object"?t:n[n.length-1]),!0):!1}func` &&
             `tion ie(t){let n=t[t.length-1];return Array.isArray(n)?n:void 0}function R(t){return String(t??"")}var oi={"&":"&amp;","<":"&lt;",">":"&gt;","'":"&#39;",'"':"&quot;"},ai=/[&<>"']/,fi=/[&<>"']/g;functi` &&
             `on D(t){let n=R(t);return ai.test(n)?n.replace(fi,i=>oi[i]):n}function k(t){return n=>{try{return t([n])}catch(i){if(i===st)return;throw i}}}var P={},U={};P["file-summary-line"]=new M.default.Template` &&
             `({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<li class="d2h-file-list-line">'),e.b(``\n``+i),e.b('    <span class="d2h-file-name-wrapper">'),e.b(``\n``+i),e.b(e.rp("<fileIcon0",t,n,"    ` &&
             `  ")),e.b('      <a href="#'),e.b(e.v(e.f("fileHtmlId",t,n,0))),e.b('" class="d2h-file-name">'),e.b(e.v(e.f("fileName",t,n,0))),e.b("</a>"),e.b(``\n``+i),e.b('      <span class="d2h-file-stats">'),e.b` &&
             `(``\n``+i),e.b('          <span class="d2h-lines-added">'),e.b(e.v(e.f("addedLines",t,n,0))),e.b("</span>"),e.b(``\n``+i),e.b('          <span class="d2h-lines-deleted">'),e.b(e.v(e.f("deletedLines",t` &&
             `,n,0))),e.b("</span>"),e.b(``\n``+i),e.b("      </span>"),e.b(``\n``+i),e.b("    </span>"),e.b(``\n``+i),e.b("</li>"),e.fl()},partials:{"<fileIcon0":{name:"fileIcon",partials:{},subs:{}}},subs:{}});P[` &&
             `"file-summary-wrapper"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<div class="d2h-file-list-wrapper '),e.b(e.v(e.f("colorScheme",t,n,0))),e.b('">'),e.b(``\n``+i)` &&
             `,e.b('    <div class="d2h-file-list-header">'),e.b(``\n``+i),e.b('        <span class="d2h-file-list-title">Files changed ('),e.b(e.v(e.f("filesNumber",t,n,0))),e.b(")</span>"),e.b(``\n``+i),e.b('    ` &&
             `    <a class="d2h-file-switch d2h-hide">hide</a>'),e.b(``\n``+i),e.b('        <a class="d2h-file-switch d2h-show">show</a>'),e.b(``\n``+i),e.b("    </div>"),e.b(``\n``+i),e.b('    <ol class="d2h-file-` &&
             `list">'),e.b(``\n``+i),e.b("    "),e.b(e.t(e.f("files",t,n,0))),e.b(``\n``+i),e.b("    </ol>"),e.b(``\n``+i),e.b("</div>"),e.fl()},partials:{},subs:{}});U["file-summary-wrapper"]=k(t=>{let n="";return` &&
             ` n+='<div class="d2h-file-list-wrapper ',n+=D(T(t,"colorScheme")),n+=``">\n    <div class="d2h-file-list-header">\n        <span class="d2h-file-list-title">Files changed (``,n+=D(T(t,"filesNumber")),` &&
             `n+=``)</span>\n        <a class="d2h-file-switch d2h-hide">hide</a>\n        <a class="d2h-file-switch d2h-show">show</a>\n    </div>\n    <ol class="d2h-file-list">\n    ``,n+=R(T(t,"files")),n+=``\n` &&
             `    </ol>\n</div>``,n});P["generic-block-header"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b("<tr>"),e.b(``\n``+i),e.b('    <td class="'),e.b(e.v(e.f("lineClass",t` &&
             `,n,0))),e.b(" "),e.b(e.v(e.d("CSSLineClass.INFO",t,n,0))),e.b('"></td>'),e.b(``\n``+i),e.b('    <td class="'),e.b(e.v(e.d("CSSLineClass.INFO",t,n,0))),e.b('">'),e.b(``\n``+i),e.b('        <div class="` &&
             `'),e.b(e.v(e.f("contentClass",t,n,0))),e.b('">'),e.s(e.f("blockHeader",t,n,1),t,n,0,156,173,"{{ }}")&&(e.rs(t,n,function(s,l,r){r.b(r.t(r.f("blockHeader",s,l,0)))}),t.pop()),e.s(e.f("blockHeader",t,n,` &&
             `1),t,n,1,0,0,"")||e.b("&nbsp;"),e.b("</div>"),e.b(``\n``+i),e.b("    </td>"),e.b(``\n``+i),e.b("</tr>"),e.fl()},partials:{},subs:{}});U["generic-block-header"]=k(t=>{let n="";if(n+=``<tr>\n    <td cla` &&
             `ss="``,n+=D(T(t,"lineClass")),n+=" ",n+=D(K(t,["CSSLineClass","INFO"])),n+=``"></td>\n    <td class="``,n+=D(K(t,["CSSLineClass","INFO"])),n+=``">\n        <div class="``,n+=D(T(t,"contentClass")),n+=` &&
             `'">',te(T(t,"blockHeader"),t)){let i=ie(t);for(let e=0;e<(i?i.length:1);e++)i&&t.push(i[e]),n+=R(T(t,"blockHeader")),i&&t.pop();t.pop()}return le(T(t,"blockHeader"))||(n+="&nbsp;"),n+=``</div>\n    </` &&
             `td>\n</tr>``,n});P["generic-empty-diff"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b("<tr>"),e.b(``\n``+i),e.b('    <td class="'),e.b(e.v(e.d("CSSLineClass.INFO",t,` &&
             `n,0))),e.b('">'),e.b(``\n``+i),e.b('        <div class="'),e.b(e.v(e.f("contentClass",t,n,0))),e.b('">'),e.b(``\n``+i),e.b("            File without changes"),e.b(``\n``+i),e.b("        </div>"),e.b(` &&
             ```\n``+i),e.b("    </td>"),e.b(``\n``+i),e.b("</tr>"),e.fl()},partials:{},subs:{}});U["generic-empty-diff"]=k(t=>{let n="";return n+=``<tr>\n    <td class="``,n+=D(K(t,["CSSLineClass","INFO"])),n+=``"` &&
             `>\n        <div class="``,n+=D(T(t,"contentClass")),n+=``">\n            File without changes\n        </div>\n    </td>\n</tr>``,n});P["generic-file-path"]=new M.default.Template({code:function(t,n,i` &&
             `){var e=this;return e.b(i=i||""),e.b('<span class="d2h-file-name-wrapper">'),e.b(``\n``+i),e.b(e.rp("<fileIcon0",t,n,"    ")),e.b('    <span class="d2h-file-name">'),e.b(e.v(e.f("fileDiffName",t,n,0))` &&
             `),e.b("</span>"),e.b(``\n``+i),e.b(e.rp("<fileTag1",t,n,"    ")),e.b("</span>"),e.b(``\n``+i),e.b('<label class="d2h-file-collapse">'),e.b(``\n``+i),e.b('    <input class="d2h-file-collapse-input" typ` &&
             `e="checkbox" name="viewed" value="viewed">'),e.b(``\n``+i),e.b("    Viewed"),e.b(``\n``+i),e.b("</label>"),e.fl()},partials:{"<fileIcon0":{name:"fileIcon",partials:{},subs:{}},"<fileTag1":{name:"fileT` &&
             `ag",partials:{},subs:{}}},subs:{}});P["generic-line"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b("<tr>"),e.b(``\n``+i),e.b('    <td class="'),e.b(e.v(e.f("lineClas` &&
             `s",t,n,0))),e.b(" "),e.b(e.v(e.f("type",t,n,0))),e.b('">'),e.b(``\n``+i),e.b("      "),e.b(e.t(e.f("lineNumber",t,n,0))),e.b(``\n``+i),e.b("    </td>"),e.b(``\n``+i),e.b('    <td class="'),e.b(e.v(e.f` &&
             `("type",t,n,0))),e.b('">'),e.b(``\n``+i),e.b('        <div class="'),e.b(e.v(e.f("contentClass",t,n,0))),e.b('">'),e.b(``\n``+i),e.s(e.f("prefix",t,n,1),t,n,0,162,238,"{{ }}")&&(e.rs(t,n,function(s,l,` &&
             `r){r.b('            <span class="d2h-code-line-prefix">'),r.b(r.t(r.f("prefix",s,l,0))),r.b("</span>"),r.b(``\n``+i)}),t.pop()),e.s(e.f("prefix",t,n,1),t,n,1,0,0,"")||(e.b('            <span class="d2` &&
             `h-code-line-prefix">&nbsp;</span>'),e.b(``\n``+i)),e.s(e.f("content",t,n,1),t,n,0,371,445,"{{ }}")&&(e.rs(t,n,function(s,l,r){r.b('            <span class="d2h-code-line-ctn">'),r.b(r.t(r.f("content",` &&
             `s,l,0))),r.b("</span>"),r.b(``\n``+i)}),t.pop()),e.s(e.f("content",t,n,1),t,n,1,0,0,"")||(e.b('            <span class="d2h-code-line-ctn"><br></span>'),e.b(``\n``+i)),e.b("        </div>"),e.b(``\n``` &&
             `+i),e.b("    </td>"),e.b(``\n``+i),e.b("</tr>"),e.fl()},partials:{},subs:{}});U["generic-line"]=k(t=>{let n="";if(n+=``<tr>\n    <td class="``,n+=D(T(t,"lineClass")),n+=" ",n+=D(T(t,"type")),n+=``">\n` &&
             `      ``,n+=R(T(t,"lineNumber")),n+=``\n    </td>\n    <td class="``,n+=D(T(t,"type")),n+=``">\n        <div class="``,n+=D(T(t,"contentClass")),n+=``">\n``,te(T(t,"prefix"),t)){let i=ie(t);for(let e=` &&
             `0;e<(i?i.length:1);e++)i&&t.push(i[e]),n+='            <span class="d2h-code-line-prefix">',n+=R(T(t,"prefix")),n+=``</span>\n``,i&&t.pop();t.pop()}if(le(T(t,"prefix"))||(n+=``            <span class=` &&
             `"d2h-code-line-prefix">&nbsp;</span>\n``),te(T(t,"content"),t)){let i=ie(t);for(let e=0;e<(i?i.length:1);e++)i&&t.push(i[e]),n+='            <span class="d2h-code-line-ctn">',n+=R(T(t,"content")),n+=` &&
             ```</span>\n``,i&&t.pop();t.pop()}return le(T(t,"content"))||(n+=``            <span class="d2h-code-line-ctn"><br></span>\n``),n+=``        </div>\n    </td>\n</tr>``,n});P["generic-wrapper"]=new M.de` &&
             `fault.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<div class="d2h-wrapper '),e.b(e.v(e.f("colorScheme",t,n,0))),e.b('">'),e.b(``\n``+i),e.b("    "),e.b(e.t(e.f("content",t,n,0))` &&
             `),e.b(``\n``+i),e.b("</div>"),e.fl()},partials:{},subs:{}});U["generic-wrapper"]=k(t=>{let n="";return n+='<div class="d2h-wrapper ',n+=D(T(t,"colorScheme")),n+=``">\n    ``,n+=R(T(t,"content")),n+=``` &&
             `\n</div>``,n});P["icon-file-added"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<svg aria-hidden="true" class="d2h-icon d2h-added" height="16" title="added" versio` &&
             `n="1.1" viewBox="0 0 14 16"'),e.b(``\n``+i),e.b('     width="14">'),e.b(``\n``+i),e.b('    <path d="M13 1H1C0.45 1 0 1.45 0 2v12c0 0.55 0.45 1 1 1h12c0.55 0 1-0.45 1-1V2c0-0.55-0.45-1-1-1z m0 13H1V2h1` &&
             `2v12zM6 9H3V7h3V4h2v3h3v2H8v3H6V9z"></path>'),e.b(``\n``+i),e.b("</svg>"),e.fl()},partials:{},subs:{}});U["icon-file-added"]=k(()=>{let t="";return t+=``<svg aria-hidden="true" class="d2h-icon d2h-add` &&
             `ed" height="16" title="added" version="1.1" viewBox="0 0 14 16"\n     width="14">\n    <path d="M13 1H1C0.45 1 0 1.45 0 2v12c0 0.55 0.45 1 1 1h12c0.55 0 1-0.45 1-1V2c0-0.55-0.45-1-1-1z m0 13H1V2h12v12` &&
             `zM6 9H3V7h3V4h2v3h3v2H8v3H6V9z"></path>\n</svg>``,t});P["icon-file-changed"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<svg aria-hidden="true" class="d2h-icon d2` &&
             `h-changed" height="16" title="modified" version="1.1"'),e.b(``\n``+i),e.b('     viewBox="0 0 14 16" width="14">'),e.b(``\n``+i),e.b('    <path d="M13 1H1C0.45 1 0 1.45 0 2v12c0 0.55 0.45 1 1 1h12c0.55` &&
             ` 0 1-0.45 1-1V2c0-0.55-0.45-1-1-1z m0 13H1V2h12v12zM4 8c0-1.66 1.34-3 3-3s3 1.34 3 3-1.34 3-3 3-3-1.34-3-3z"></path>'),e.b(``\n``+i),e.b("</svg>"),e.fl()},partials:{},subs:{}});U["icon-file-changed"]=` &&
             `k(()=>{let t="";return t+=``<svg aria-hidden="true" class="d2h-icon d2h-changed" height="16" title="modified" version="1.1"\n     viewBox="0 0 14 16" width="14">\n    <path d="M13 1H1C0.45 1 0 1.45 0 ` &&
             `2v12c0 0.55 0.45 1 1 1h12c0.55 0 1-0.45 1-1V2c0-0.55-0.45-1-1-1z m0 13H1V2h12v12zM4 8c0-1.66 1.34-3 3-3s3 1.34 3 3-1.34 3-3 3-3-1.34-3-3z"></path>\n</svg>``,t});P["icon-file-deleted"]=new M.default.Te` &&
             `mplate({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<svg aria-hidden="true" class="d2h-icon d2h-deleted" height="16" title="removed" version="1.1"'),e.b(``\n``+i),e.b('     viewBox="0 0 1` &&
             `4 16" width="14">'),e.b(``\n``+i),e.b('    <path d="M13 1H1C0.45 1 0 1.45 0 2v12c0 0.55 0.45 1 1 1h12c0.55 0 1-0.45 1-1V2c0-0.55-0.45-1-1-1z m0 13H1V2h12v12zM11 9H3V7h8v2z"></path>'),e.b(``\n``+i),e.b` &&
             `("</svg>"),e.fl()},partials:{},subs:{}});U["icon-file-deleted"]=k(()=>{let t="";return t+=``<svg aria-hidden="true" class="d2h-icon d2h-deleted" height="16" title="removed" version="1.1"\n     viewBox` &&
             `="0 0 14 16" width="14">\n    <path d="M13 1H1C0.45 1 0 1.45 0 2v12c0 0.55 0.45 1 1 1h12c0.55 0 1-0.45 1-1V2c0-0.55-0.45-1-1-1z m0 13H1V2h12v12zM11 9H3V7h8v2z"></path>\n</svg>``,t});P["icon-file-renam` &&
             `ed"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<svg aria-hidden="true" class="d2h-icon d2h-moved" height="16" title="renamed" version="1.1"'),e.b(``\n``+i),e.b('` &&
             `     viewBox="0 0 14 16" width="14">'),e.b(``\n``+i),e.b('    <path d="M6 9H3V7h3V4l5 4-5 4V9z m8-7v12c0 0.55-0.45 1-1 1H1c-0.55 0-1-0.45-1-1V2c0-0.55 0.45-1 1-1h12c0.55 0 1 0.45 1 1z m-1 0H1v12h12V2z` &&
             `"></path>'),e.b(``\n``+i),e.b("</svg>"),e.fl()},partials:{},subs:{}});U["icon-file-renamed"]=k(()=>{let t="";return t+=``<svg aria-hidden="true" class="d2h-icon d2h-moved" height="16" title="renamed" ` &&
             `version="1.1"\n     viewBox="0 0 14 16" width="14">\n    <path d="M6 9H3V7h3V4l5 4-5 4V9z m8-7v12c0 0.55-0.45 1-1 1H1c-0.55 0-1-0.45-1-1V2c0-0.55 0.45-1 1-1h12c0.55 0 1 0.45 1 1z m-1 0H1v12h12V2z"></p` &&
             `ath>\n</svg>``,t});P["icon-file"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<svg aria-hidden="true" class="d2h-icon" height="16" version="1.1" viewBox="0 0 12 16` &&
             `" width="12">'),e.b(``\n``+i),e.b('    <path d="M6 5H2v-1h4v1zM2 8h7v-1H2v1z m0 2h7v-1H2v1z m0 2h7v-1H2v1z m10-7.5v9.5c0 0.55-0.45 1-1 1H1c-0.55 0-1-0.45-1-1V2c0-0.55 0.45-1 1-1h7.5l3.5 3.5z m-1 0.5L8` &&
             ` 2H1v12h10V5z"></path>'),e.b(``\n``+i),e.b("</svg>"),e.fl()},partials:{},subs:{}});U["icon-file"]=k(()=>{let t="";return t+=``<svg aria-hidden="true" class="d2h-icon" height="16" version="1.1" viewBox` &&
             `="0 0 12 16" width="12">\n    <path d="M6 5H2v-1h4v1zM2 8h7v-1H2v1z m0 2h7v-1H2v1z m0 2h7v-1H2v1z m10-7.5v9.5c0 0.55-0.45 1-1 1H1c-0.55 0-1-0.45-1-1V2c0-0.55 0.45-1 1-1h7.5l3.5 3.5z m-1 0.5L8 2H1v12h1` &&
             `0V5z"></path>\n</svg>``,t});P["line-by-line-file-diff"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<div id="'),e.b(e.v(e.f("fileHtmlId",t,n,0))),e.b('" class="d2h` &&
             `-file-wrapper" data-lang="'),e.b(e.v(e.d("file.language",t,n,0))),e.b('">'),e.b(``\n``+i),e.b('    <div class="d2h-file-header">'),e.b(``\n``+i),e.b("    "),e.b(e.t(e.f("filePath",t,n,0))),e.b(``\n``+` &&
             `i),e.b("    </div>"),e.b(``\n``+i),e.b('    <div class="d2h-file-diff'),e.s(e.f("wrapLines",t,n,1),t,n,0,188,203,"{{ }}")&&(e.rs(t,n,function(s,l,r){r.b(" d2h-wrap-lines")}),t.pop()),e.b('">'),e.b(``\` &&
             `n``+i),e.b('        <div class="d2h-code-wrapper">'),e.b(``\n``+i),e.b('            <table class="d2h-diff-table">'),e.b(``\n``+i),e.b('                <tbody class="d2h-diff-tbody">'),e.b(``\n``+i),e` &&
             `.b("                "),e.b(e.t(e.f("diffs",t,n,0))),e.b(``\n``+i),e.b("                </tbody>"),e.b(``\n``+i),e.b("            </table>"),e.b(``\n``+i),e.b("        </div>"),e.b(``\n``+i),e.b("    <` &&
             `/div>"),e.b(``\n``+i),e.b("</div>"),e.fl()},partials:{},subs:{}});U["line-by-line-file-diff"]=k(t=>{let n="";if(n+='<div id="',n+=D(T(t,"fileHtmlId")),n+='" class="d2h-file-wrapper" data-lang="',n+=D(` &&
             `K(t,["file","language"])),n+=``">\n    <div class="d2h-file-header">\n    ``,n+=R(T(t,"filePath")),n+=``\n    </div>\n    <div class="d2h-file-diff``,te(T(t,"wrapLines"),t)){let i=ie(t);for(let e=0;e<` &&
             `(i?i.length:1);e++)i&&t.push(i[e]),n+=" d2h-wrap-lines",i&&t.pop();t.pop()}return n+=``">\n        <div class="d2h-code-wrapper">\n            <table class="d2h-diff-table">\n                <tbody cl` &&
             `ass="d2h-diff-tbody">\n                ``,n+=R(T(t,"diffs")),n+=``\n                </tbody>\n            </table>\n        </div>\n    </div>\n</div>``,n});P["line-by-line-numbers"]=new M.default.Tem` &&
             `plate({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<div class="line-num1">'),e.b(e.v(e.f("oldNumber",t,n,0))),e.b("</div>"),e.b(``\n``+i),e.b('<div class="line-num2">'),e.b(e.v(e.f("newNu` &&
             `mber",t,n,0))),e.b("</div>"),e.fl()},partials:{},subs:{}});U["line-by-line-numbers"]=k(t=>{let n="";return n+='<div class="line-num1">',n+=D(T(t,"oldNumber")),n+=``</div>\n<div class="line-num2">``,n+` &&
             `=D(T(t,"newNumber")),n+="</div>",n});P["side-by-side-file-diff"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<div id="'),e.b(e.v(e.f("fileHtmlId",t,n,0))),e.b('" c` &&
             `lass="d2h-file-wrapper" data-lang="'),e.b(e.v(e.d("file.language",t,n,0))),e.b('">'),e.b(``\n``+i),e.b('    <div class="d2h-file-header">'),e.b(``\n``+i),e.b("      "),e.b(e.t(e.f("filePath",t,n,0))),` &&
             `e.b(``\n``+i),e.b("    </div>"),e.b(``\n``+i),e.b('    <div class="d2h-files-diff">'),e.b(``\n``+i),e.b('        <div class="d2h-file-side-diff">'),e.b(``\n``+i),e.b('            <div class="d2h-code-` &&
             `wrapper">'),e.b(``\n``+i),e.b('                <table class="d2h-diff-table">'),e.b(``\n``+i),e.b('                    <tbody class="d2h-diff-tbody">'),e.b(``\n``+i),e.b("                    "),e.b(e.` &&
             `t(e.d("diffs.left",t,n,0))),e.b(``\n``+i),e.b("                    </tbody>"),e.b(``\n``+i),e.b("                </table>"),e.b(``\n``+i),e.b("            </div>"),e.b(``\n``+i),e.b("        </div>"),` &&
             `e.b(``\n``+i),e.b('        <div class="d2h-file-side-diff">'),e.b(``\n``+i),e.b('            <div class="d2h-code-wrapper">'),e.b(``\n``+i),e.b('                <table class="d2h-diff-table">'),e.b(``` &&
             `\n``+i),e.b('                    <tbody class="d2h-diff-tbody">'),e.b(``\n``+i),e.b("                    "),e.b(e.t(e.d("diffs.right",t,n,0))),e.b(``\n``+i),e.b("                    </tbody>"),e.b(``\`.
    result = result &&
             `n``+i),e.b("                </table>"),e.b(``\n``+i),e.b("            </div>"),e.b(``\n``+i),e.b("        </div>"),e.b(``\n``+i),e.b("    </div>"),e.b(``\n``+i),e.b("</div>"),e.fl()},partials:{},subs:` &&
             `{}});U["side-by-side-file-diff"]=k(t=>{let n="";return n+='<div id="',n+=D(T(t,"fileHtmlId")),n+='" class="d2h-file-wrapper" data-lang="',n+=D(K(t,["file","language"])),n+=``">\n    <div class="d2h-fi` &&
             `le-header">\n      ``,n+=R(T(t,"filePath")),n+=``\n    </div>\n    <div class="d2h-files-diff">\n        <div class="d2h-file-side-diff">\n            <div class="d2h-code-wrapper">\n                <` &&
             `table class="d2h-diff-table">\n                    <tbody class="d2h-diff-tbody">\n                    ``,n+=R(K(t,["diffs","left"])),n+=``\n                    </tbody>\n                </table>\n   ` &&
             `         </div>\n        </div>\n        <div class="d2h-file-side-diff">\n            <div class="d2h-code-wrapper">\n                <table class="d2h-diff-table">\n                    <tbody class=` &&
             `"d2h-diff-tbody">\n                    ``,n+=R(K(t,["diffs","right"])),n+=``\n                    </tbody>\n                </table>\n            </div>\n        </div>\n    </div>\n</div>``,n});P["si` &&
             `de-by-side-wrapped-file-diff"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<div id="'),e.b(e.v(e.f("fileHtmlId",t,n,0))),e.b('" class="d2h-file-wrapper" data-lang=` &&
             `"'),e.b(e.v(e.d("file.language",t,n,0))),e.b('">'),e.b(``\n``+i),e.b('    <div class="d2h-file-header">'),e.b(``\n``+i),e.b("      "),e.b(e.t(e.f("filePath",t,n,0))),e.b(``\n``+i),e.b("    </div>"),e.` &&
             `b(``\n``+i),e.b('    <div class="d2h-files-diff d2h-wrap-lines">'),e.b(``\n``+i),e.b('        <div class="d2h-code-wrapper">'),e.b(``\n``+i),e.b('            <table class="d2h-diff-table">'),e.b(``\n` &&
             ```+i),e.b("                <colgroup><col><col><col><col></colgroup>"),e.b(``\n``+i),e.b('                <tbody class="d2h-diff-tbody">'),e.b(``\n``+i),e.b("                "),e.b(e.t(e.d("diffs.left` &&
             `",t,n,0))),e.b(``\n``+i),e.b("                </tbody>"),e.b(``\n``+i),e.b("            </table>"),e.b(``\n``+i),e.b("        </div>"),e.b(``\n``+i),e.b("    </div>"),e.b(``\n``+i),e.b("</div>"),e.fl(` &&
             `)},partials:{},subs:{}});U["side-by-side-wrapped-file-diff"]=k(t=>{let n="";return n+='<div id="',n+=D(T(t,"fileHtmlId")),n+='" class="d2h-file-wrapper" data-lang="',n+=D(K(t,["file","language"])),n+=` &&
             ```">\n    <div class="d2h-file-header">\n      ``,n+=R(T(t,"filePath")),n+=``\n    </div>\n    <div class="d2h-files-diff d2h-wrap-lines">\n        <div class="d2h-code-wrapper">\n            <table c` &&
             `lass="d2h-diff-table">\n                <colgroup><col><col><col><col></colgroup>\n                <tbody class="d2h-diff-tbody">\n                ``,n+=R(K(t,["diffs","left"])),n+=``\n               ` &&
             ` </tbody>\n            </table>\n        </div>\n    </div>\n</div>``,n});P["side-by-side-wrapped-info"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b("<tr>"),e.b(``\` &&
             `n``+i),e.b('    <td colspan="4" class="d2h-info">'),e.b(``\n``+i),e.b('        <div class="d2h-code-side-line">'),e.s(e.f("content",t,n,1),t,n,0,95,108,"{{ }}")&&(e.rs(t,n,function(s,l,r){r.b(r.t(r.f(` &&
             `"content",s,l,0)))}),t.pop()),e.s(e.f("content",t,n,1),t,n,1,0,0,"")||e.b("&nbsp;"),e.b("</div>"),e.b(``\n``+i),e.b("    </td>"),e.b(``\n``+i),e.b("</tr>"),e.fl()},partials:{},subs:{}});U["side-by-sid` &&
             `e-wrapped-info"]=k(t=>{let n="";if(n+=``<tr>\n    <td colspan="4" class="d2h-info">\n        <div class="d2h-code-side-line">``,te(T(t,"content"),t)){let i=ie(t);for(let e=0;e<(i?i.length:1);e++)i&&t.` &&
             `push(i[e]),n+=R(T(t,"content")),i&&t.pop();t.pop()}return le(T(t,"content"))||(n+="&nbsp;"),n+=``</div>\n    </td>\n</tr>``,n});P["side-by-side-wrapped-line"]=new M.default.Template({code:function(t,n` &&
             `,i){var e=this;return e.b(i=i||""),e.b("<tr>"),e.b(``\n``+i),e.s(e.f("sides",t,n,1),t,n,0,19,421,"{{ }}")&&(e.rs(t,n,function(s,l,r){r.b('    <td class="'),r.b(r.v(r.f("lineClass",s,l,0))),r.b(" "),r.` &&
             `b(r.v(r.f("type",s,l,0))),r.b('">'),r.b(``\n``+i),r.b("      "),r.b(r.t(r.f("lineNumber",s,l,0))),r.b(``\n``+i),r.b("    </td>"),r.b(``\n``+i),r.b('    <td class="'),r.b(r.v(r.f("type",s,l,0))),r.b('"` &&
             `>'),r.b(``\n``+i),r.b('        <div class="'),r.b(r.v(r.f("contentClass",s,l,0))),r.b('">'),r.b(``\n``+i),r.b('            <span class="d2h-code-line-prefix">'),r.s(r.f("prefix",s,l,1),s,l,0,216,228,"` &&
             `{{ }}")&&(r.rs(s,l,function(a,o,f){f.b(f.t(f.f("prefix",a,o,0)))}),s.pop()),r.s(r.f("prefix",s,l,1),s,l,1,0,0,"")||r.b("&nbsp;"),r.b("</span>"),r.b(``\n``+i),r.b('            <span class="d2h-code-lin` &&
             `e-ctn">'),r.s(r.f("content",s,l,1),s,l,0,331,344,"{{ }}")&&(r.rs(s,l,function(a,o,f){f.b(f.t(f.f("content",a,o,0)))}),s.pop()),r.s(r.f("content",s,l,1),s,l,1,0,0,"")||r.b("<br>"),r.b("</span>"),r.b(``` &&
             `\n``+i),r.b("        </div>"),r.b(``\n``+i),r.b("    </td>"),r.b(``\n``+i)}),t.pop()),e.b("</tr>"),e.fl()},partials:{},subs:{}});U["side-by-side-wrapped-line"]=k(t=>{let n="";if(n+=``<tr>\n``,te(T(t,"` &&
             `sides"),t)){let i=ie(t);for(let e=0;e<(i?i.length:1);e++){if(i&&t.push(i[e]),n+='    <td class="',n+=D(T(t,"lineClass")),n+=" ",n+=D(T(t,"type")),n+=``">\n      ``,n+=R(T(t,"lineNumber")),n+=``\n    <` &&
             `/td>\n    <td class="``,n+=D(T(t,"type")),n+=``">\n        <div class="``,n+=D(T(t,"contentClass")),n+=``">\n            <span class="d2h-code-line-prefix">``,te(T(t,"prefix"),t)){let s=ie(t);for(let ` &&
             `l=0;l<(s?s.length:1);l++)s&&t.push(s[l]),n+=R(T(t,"prefix")),s&&t.pop();t.pop()}if(le(T(t,"prefix"))||(n+="&nbsp;"),n+=``</span>\n            <span class="d2h-code-line-ctn">``,te(T(t,"content"),t)){l` &&
             `et s=ie(t);for(let l=0;l<(s?s.length:1);l++)s&&t.push(s[l]),n+=R(T(t,"content")),s&&t.pop();t.pop()}le(T(t,"content"))||(n+="<br>"),n+=``</span>\n        </div>\n    </td>\n``,i&&t.pop()}t.pop()}retur` &&
             `n n+="</tr>",n});P["tag-file-added"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<span class="d2h-tag d2h-added d2h-added-tag">ADDED</span>'),e.fl()},partials:{},s` &&
             `ubs:{}});U["tag-file-added"]=k(()=>{let t="";return t+='<span class="d2h-tag d2h-added d2h-added-tag">ADDED</span>',t});P["tag-file-changed"]=new M.default.Template({code:function(t,n,i){var e=this;re` &&
             `turn e.b(i=i||""),e.b('<span class="d2h-tag d2h-changed d2h-changed-tag">CHANGED</span>'),e.fl()},partials:{},subs:{}});U["tag-file-changed"]=k(()=>{let t="";return t+='<span class="d2h-tag d2h-change` &&
             `d d2h-changed-tag">CHANGED</span>',t});P["tag-file-deleted"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<span class="d2h-tag d2h-deleted d2h-deleted-tag">DELETED<` &&
             `/span>'),e.fl()},partials:{},subs:{}});U["tag-file-deleted"]=k(()=>{let t="";return t+='<span class="d2h-tag d2h-deleted d2h-deleted-tag">DELETED</span>',t});P["tag-file-renamed"]=new M.default.Templa` &&
             `te({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<span class="d2h-tag d2h-moved d2h-moved-tag">RENAMED</span>'),e.fl()},partials:{},subs:{}});U["tag-file-renamed"]=k(()=>{let t="";return t` &&
             `+='<span class="d2h-tag d2h-moved d2h-moved-tag">RENAMED</span>',t});var Oe=class{constructor({compiledTemplates:n={},rawTemplates:i={}}){let e=Object.entries(i).reduce((s,[l,r])=>{let a=Sn.default.co` &&
             `mpile(r,{asString:!1});return Object.assign(Object.assign({},s),{[l]:a})},{});this.preCompiledTemplates=Object.assign(Object.assign(Object.assign({},P),n),e)}static compile(n){return Sn.default.compil` &&
             `e(n,{asString:!1})}render(n,i,e,s,l){var r;let a=this.templateKey(n,i);try{let o=this.preCompiledTemplates[a],f=o===P[a]&&!l?U[a]:void 0;return(r=f?.(e))!==null&&r!==void 0?r:o.render(e,s,l)}catch{thr` &&
             `ow new Error(``Could not find template to render '${a}'``)}}template(n,i){return this.preCompiledTemplates[this.templateKey(n,i)]}templateKey(n,i){return``${n}-${i}``}};var ot=Object.assign(Object.ass` &&
             `ign(Object.assign({},vn),xn),{outputFormat:Mn.LINE_BY_LINE,drawFileList:!0});function at(t,n={}){return Ze(t,Object.assign(Object.assign({},ot),n))}function ft(t,n={}){let i=Object.assign(Object.assig` &&
             `n({},ot),n),e=typeof t=="string"?Ze(t,i):t,s=new Oe(i),{colorScheme:l}=i,r={colorScheme:l},a=i.drawFileList?new Xe(s,r).render(e):"",o=i.outputFormat==="side-by-side"?new Pe(s,i).render(e):new De(s,i)` &&
             `.render(e);return a+o}return gt(ci)})();` && |\n|.

  ENDMETHOD.

ENDCLASS.
