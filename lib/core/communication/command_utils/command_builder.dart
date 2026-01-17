import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'bytes_utils.dart';



class CommandBuilder {
  final _buffer = BytesBuilder();

  int get length => _buffer.length;

  CommandBuilder addBoolean(bool boolean) {
    _buffer.addByte(boolean ? 1 : 0);
    return this;
  }

  CommandBuilder addByte(int byte) {
    _buffer.addByte(byte);
    return this;
  }

  CommandBuilder addByteList(Uint8List bytes) {
    _buffer.add(bytes);
    return this;
  }

  CommandBuilder add16Int(int short) {
    final data = ByteData(kInt16ByteCount);
    data.setInt16(0, short, Endian.big);
    _buffer.add(data.buffer.asUint8List());
    return this;
  }

  CommandBuilder add24Int(int integer) {
    _buffer.add(integer.toBytes(3));
    return this;
  }

  CommandBuilder add32Int(int integer) {
    final data = ByteData(kInt32ByteCount);
    data.setInt32(0, integer, Endian.big);
    _buffer.add(data.buffer.asUint8List());
    return this;
  }

  CommandBuilder add64Int(int integer) {
    final data = ByteData(kInt64ByteCount);
    data.setInt64(0, integer, Endian.big);
    _buffer.add(data.buffer.asUint8List());
    return this;
  }

  CommandBuilder addInteger(int integer, {required int bytesCount}) {
    _buffer.add(integer.toBytes(bytesCount));
    return this;
  }

  CommandBuilder addString(String? string, {int sizeBytesCount = 1}) {
    if (string == null || string.isEmpty) {
      addInteger(0, bytesCount: sizeBytesCount);
      return this;
    }
    var bytes = utf8.encode(string);
    if (bytes.length < pow(2, sizeBytesCount * kInt8ByteCount)) {
      addInteger(bytes.length, bytesCount: sizeBytesCount);
      _buffer.add(bytes);
    }
    return this;
  }

  CommandBuilder addMD5(String string, {bool hasCount = true}) {
    if (string.isEmpty) return this;
    var strMd5 = md5.convert(string.codeUnits).toString().toUpperCase();
    return addString(strMd5, sizeBytesCount: hasCount? 1 : 0);
  }

  CommandBuilder addIPv4Address(String ipAddress) {
    final ipSplit = ipAddress.split(".");
    if (ipSplit.length != kIPv4ByteCount) return this;
    try {
      final tempBuffer = Uint8List(kIPv4ByteCount);
      for (int i = 0; i < ipSplit.length; i++) {
        tempBuffer[i] = int.parse(ipSplit[i]);
      }
      _buffer.add(tempBuffer);
    } catch (_) {}
    return this;
  }

  CommandBuilder addDate(DateTime? dateTime) {
    _buffer.add(
      dateTime != null && dateTime.year >= 2000
          ? [dateTime.day, dateTime.month, dateTime.year - 2000]
          : [0, 0, 0],
    );
    return this;
  }

  CommandBuilder addTime(DateTime? dateTime) {
    _buffer.add(
      dateTime != null
          ? [dateTime.hour, dateTime.minute, dateTime.second]
          : [0, 0, 0],
    );
    return this;
  }

  CommandBuilder addDateTime(DateTime? dateTime) {
    addDate(dateTime);
    addTime(dateTime);
    return this;
  }

  CommandBuilder merge(CommandBuilder builder) {
    if (builder.length > 0) _buffer.add(builder.build());
    return this;
  }

  void clear() => _buffer.clear();

  Uint8List build() => _buffer.toBytes();

  static CommandBuilder fromArray(Uint8List array) =>
      CommandBuilder().._buffer.add(array);
}

extension UtilsIntToByteExtension on int {
  Uint8List toBytes([int? bytesCount]) {
    bytesCount ??= kInt32ByteCount;
    if (bytesCount > kInt64ByteCount) return Uint8List(0);
    ByteData buffer = ByteData(kInt64ByteCount);
    buffer.setUint64(0, this, Endian.big);
    return buffer.buffer.asUint8List().sublist(kInt64ByteCount - bytesCount);
  }

  List<bool> toBits({int? bitsCount, int? bytesCount}) {
    bitsCount ??= (bytesCount ?? kInt8ByteCount) * kByteBitCount;
    final buffer = <bool>[];
    for (int i = 0; i < bitsCount; i++) {
      final position = Endian.host == Endian.little ? bitsCount - i - 1 : i;
      buffer.add((this >> position) & 0x1 == 0x1);
    }
    return buffer;
  }
}