import 'package:flutter/material.dart';

/// Red social vinculada a un contacto.
class Social {
  final String net, handle, meta;
  const Social(this.net, this.handle, this.meta);
}

/// Actividad reciente mostrada en la ficha.
class Activity {
  final String icon, title, time;
  const Activity(this.icon, this.title, this.time);
}

/// Contacto enriquecido (agenda + redes sociales + reputación).
class Contact {
  final String id, name, num, type, city, carrier, email, job, mutual;
  final String? img;
  final int colorValue;
  final bool verified, fav, biz;
  final int spam, reports;
  final List<Social> socials;
  final List<Activity> act;

  const Contact({
    required this.id,
    required this.name,
    required this.num,
    required this.type,
    required this.city,
    required this.carrier,
    this.email = '',
    this.job = '',
    this.mutual = '',
    this.img,
    required this.colorValue,
    this.verified = false,
    this.fav = false,
    this.biz = false,
    this.spam = 0,
    this.reports = 0,
    this.socials = const [],
    this.act = const [],
  });

  Color get color => Color(colorValue);
  String get typeShort => type.split(' · ').first;
  String get initials {
    final parts = name.split(' ').where((w) => w.isNotEmpty).toList();
    return parts.take(2).map((w) => w[0]).join().toUpperCase();
  }
}

/// Llamada del historial. [dir]: in | out | miss.
class CallEntry {
  final String contactId, dir, time, day, dur;
  final bool rec, video, spam, blocked;
  const CallEntry({
    required this.contactId,
    required this.dir,
    required this.time,
    required this.day,
    this.dur = '—',
    this.rec = false,
    this.video = false,
    this.spam = false,
    this.blocked = false,
  });
}

/// Mensaje individual capturado en modo incógnito.
class ChatMsg {
  final bool incoming;
  final String text, time;
  const ChatMsg(this.incoming, this.text, this.time);
}

/// Conversación capturada (nunca se abre la app original).
class ChatThread {
  final String app, acc, name, time, prev;
  final int unread;
  final List<ChatMsg> msgs;
  const ChatThread({
    required this.app,
    required this.acc,
    required this.name,
    required this.time,
    required this.prev,
    required this.unread,
    required this.msgs,
  });
}

/// Cuenta conectada de una app de mensajería (máx. 4 por app).
class Account {
  final String id, name, num;
  const Account({required this.id, required this.name, required this.num});
}

/// App de mensajería soportada por el modo incógnito.
class MessagingApp {
  final String key, label, icon;
  final int colorValue;
  const MessagingApp({
    required this.key,
    required this.label,
    required this.icon,
    required this.colorValue,
  });
  Color get color => Color(colorValue);
}
