import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../map/data/models/obstacle.dart';
import 'models/new_report.dart';
import 'report_repository.dart';

/// Envia o registro para a API de verdade, em DOIS pedidos seguidos:
///
///   1) POST /fotos       -> manda o arquivo da foto, recebe a URL pública
///   2) POST /ocorrencias -> manda categoria, coordenadas e essa URL
///
/// A API não aceita a ocorrência sem uma foto que ela mesma já recebeu.
class ApiReportRepository implements ReportRepository {
  ApiReportRepository(this._client);

  final ApiClient _client;

  @override
  Future<Obstacle> submit(NewReport report) async {
    final photoUrl = await _uploadPhoto(report.photoPath);
    return _createOccurrence(report, photoUrl);
  }

  // ------------------------------------------------------------ 1) a foto

  Future<String> _uploadPhoto(String path) async {
    try {
      // multipart/form-data: é o formato para enviar ARQUIVOS. O campo se
      // chama `foto`, como o backend espera.
      final form = FormData.fromMap({
        'foto': await MultipartFile.fromFile(
          path,
          filename: _fileName(path),
          // O backend confere o tipo (JPEG, PNG ou WebP), então informamos.
          contentType: DioMediaType.parse(_mimeType(path)),
        ),
      });

      final response = await _client.dio.post<Map<String, dynamic>>(
        ApiConstants.photos,
        data: form,
      );

      final url = response.data?['url'];
      if (url is! String || url.isEmpty) {
        throw const ApiException(
          ApiErrorType.unknown,
          'O servidor não devolveu o endereço da foto.',
        );
      }
      return url;
    } on DioException catch (error) {
      // 400 neste endpoint = formato não permitido ou arquivo maior que 5 MB.
      if (error.response?.statusCode == 400) {
        throw const ApiException(
          ApiErrorType.validation,
          'A foto não foi aceita. Use JPEG, PNG ou WebP de até 5 MB.',
          statusCode: 400,
        );
      }
      throw ApiException.from(error);
    } catch (error) {
      throw ApiException.from(error);
    }
  }

  // ---------------------------------------------------- 2) a ocorrência

  Future<Obstacle> _createOccurrence(NewReport report, String photoUrl) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        ApiConstants.obstacles,
        // Um Map vira JSON sozinho (o Dio põe o Content-Type certo).
        data: {
          'category': report.category.apiValue, // o slug, ex.: rampa_ausente
          'latitude': report.latitude,
          'longitude': report.longitude,
          'photo_url': photoUrl,
        },
      );

      final data = response.data;
      if (data == null) {
        throw const ApiException(
          ApiErrorType.unknown,
          'O servidor não devolveu o obstáculo criado.',
        );
      }
      // A resposta tem o mesmo formato de cada item do GET /ocorrencias.
      return Obstacle.fromJson(data);
    } catch (error) {
      // 401, 422, 429 (limite de 3 por hora)... viram mensagens prontas.
      throw ApiException.from(error);
    }
  }

  // ---------------------------------------------------------- utilidades

  static String _fileName(String path) => path.split(RegExp(r'[\\/]')).last;

  static String _mimeType(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }
}
