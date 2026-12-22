"use strict";
self.addEventListener("push",event=>{
  let payload={};
  try{payload=event.data?event.data.json():{};}catch(_){payload={body:event.data?event.data.text():""};}
  const title=payload.title||"موكب الشهيد محمد العسكري";
  const options={
    body:payload.body||"لديك تنويه جديد من الموكب.",
    icon:payload.icon||"https://mawkib-mohammed-askari.floot.app/_cdn/media/K8mszpHbkDAxZRaNZo.png",
    badge:payload.badge||"https://mawkib-mohammed-askari.floot.app/_cdn/media/K8mszpHbkDAxZRaNZo.png",
    tag:payload.tag||"mawkib-notification",
    data:{url:payload.url||"https://mokebalshedmohammed.devs.surf/"}
  };
  event.waitUntil(self.registration.showNotification(title,options));
});
self.addEventListener("notificationclick",event=>{
  event.notification.close();
  const target=event.notification.data&&event.notification.data.url
    ?event.notification.data.url
    :"https://mokebalshedmohammed.devs.surf/";
  event.waitUntil((async()=>{
    const windows=await clients.matchAll({type:"window",includeUncontrolled:true});
    for(const client of windows){
      if("focus" in client){
        await client.focus();
        if("navigate" in client)await client.navigate(target);
        return;
      }
    }
    if(clients.openWindow)await clients.openWindow(target);
  })());
});
self.addEventListener("install",event=>{event.waitUntil(self.skipWaiting());});
self.addEventListener("activate",event=>{event.waitUntil(self.clients.claim());});
