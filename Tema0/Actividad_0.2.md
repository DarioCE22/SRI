# Actividad 0.2 - TCP vs UDP

[⬅ Volver al índice](../README.md)

## 1. ¿Diferencias entre UDP y TCP?

| Característica | TCP | UDP |
| :--- | :--- | :--- |
| Conexión | Orientado a conexión: antes de enviar datos se establece la conexión (*three-way handshake*) | Sin conexión: envía los datagramas directamente |
| Fiabilidad | Fiable: usa confirmaciones (ACK) y retransmite lo que se pierde | No fiable (*best effort*): no confirma ni retransmite |
| Orden | Entrega los datos en orden (números de secuencia) | Los datagramas pueden llegar desordenados o duplicados |
| Control de flujo y congestión | Sí (ventana deslizante) | No |
| Cabecera | Mínimo 20 bytes | 8 bytes |
| Velocidad | Más lento, por la sobrecarga de control | Más rápido y con menos latencia |
| Uso típico | Transferencias en las que no se puede perder ningún byte | Aplicaciones en tiempo real o consultas cortas |

## 2. ¿Qué aplicaciones usan TCP?

HTTP/HTTPS (80/443), SMTP (25), POP3 (110), IMAP (143), SSH (22), Telnet (23), FTP (20/21) y MySQL (3306).

## 3. ¿Qué aplicaciones usan UDP?

DNS (53), DHCP (67/68), TFTP (69), NTP (123), SNMP (161), VoIP, streaming en directo, videojuegos online y HTTP/3 (QUIC).

Servicios TCP y UDP escuchando en la máquina virtual. Apache (80) y MySQL (3306) usan TCP; el DNS local de `systemd-resolved` (53) y DHCP usan UDP:

![Puertos TCP y UDP en escucha con ss](capturas/Actividad_0.2_01_puertos_tcp_udp.png)

## 4. ¿Qué capa almacena el puerto?

La **capa de transporte** (capa 4 OSI). Los puertos de origen y destino van en la cabecera TCP o UDP.

## 5. ¿Qué capa almacena la dirección IP?

La **capa de red** o capa de Internet (capa 3 OSI). Las direcciones IP de origen y destino van en la cabecera IP.

## 6. ¿Qué es el three-way handshake?

Es la negociación en tres pasos con la que TCP establece una conexión antes de enviar datos:

1. **SYN**: el cliente pide abrir la conexión y envía su número de secuencia inicial.
2. **SYN-ACK**: el servidor acepta, confirma el número del cliente (`ack = seq_cliente + 1`) y envía su propio número de secuencia.
3. **ACK**: el cliente confirma el número del servidor. La conexión queda establecida.

Captura real con `tcpdump` de una conexión al Apache local (`curl http://localhost/`). Se ven los tres pasos: `[S]`, `[S.]` y `[.]`. Después van los datos HTTP (`[P.]`) y el cierre de la conexión con `FIN` (`[F.]`):

![Three-way handshake capturado con tcpdump](capturas/Actividad_0.2_02_three_way_handshake_tcpdump.png)
