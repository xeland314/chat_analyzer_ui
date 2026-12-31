// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get name => 'Chat Analyzer';

  @override
  String get home_action_tooltip => 'Ver Chat Completo';

  @override
  String get home_action_display => 'Opciones de Visualización';

  @override
  String get home_action_reset => 'Reiniciar Análisis';

  @override
  String get home_action_logs => 'Ver Registros';

  @override
  String get initial_view_message_1 => 'Arrastra y suelta tu archivo .txt o .zip aquí';

  @override
  String get initial_view_message_2 => 'o';

  @override
  String get initial_view_message_3 => 'Cargar archivo de chat (.txt, .zip)';

  @override
  String get initial_view_credits_button => 'Créditos';

  @override
  String get cat_phrase_1 => '¡Miau!';

  @override
  String get cat_phrase_2 => 'Purr.';

  @override
  String get cat_phrase_3 => '¡Nyan!';

  @override
  String get cat_phrase_4 => 'Analizando chats...';

  @override
  String get cat_phrase_5 => 'Vi algo que no debí ver...';

  @override
  String get cat_phrase_6 => 'Gatito trabajando, no molestar...';

  @override
  String get cat_phrase_7 => 'Calculando los chismes... esto tomará un momento.';

  @override
  String get cat_phrase_8 => 'Contando emojis... 😼';

  @override
  String get cat_phrase_9 => 'Conspirando para dominar el mundo... o solo el chat.';

  @override
  String get cat_phrase_10 => 'Limpiando las patitas... ya casi termino.';

  @override
  String get credits_modal_title => 'Créditos';

  @override
  String get credits_modal_intro => 'Desarrollado por xeland314.';

  @override
  String get credits_modal_my_name => '(Christopher Villamarin), 2025.';

  @override
  String get credits_modal_github_profile => 'Perfil de GitHub';

  @override
  String get credits_modal_portfolio => 'Portafolio';

  @override
  String get credits_modal_donations => 'Donaciones';

  @override
  String get credits_modal_close_button => 'Cerrar';

  @override
  String get credits_modal_buy_me_a_cookie_semantic_label => 'Cómprame una galleta en https://www.buymeacoffee.com/xeland314';

  @override
  String get credits_modal_buy_me_a_coffee_semantic_label => 'Cómprame un café en ko-fi.com/C0C41DCI4T';

  @override
  String get disclaimer_modal_text => 'Esta app analiza solo chats que exportas manualmente de WhatsApp.';

  @override
  String get disclaimer_modal_privacy_notice_title => 'Aviso de Privacidad';

  @override
  String get disclaimer_modal_privacy_notice_content => 'Esta aplicación procesa únicamente chats que tú exportas manualmente desde WhatsApp. No accede a tu cuenta ni recopila información automáticamente. Todos los datos se analizan localmente en tu dispositivo y se anonimiza la información sensible para proteger la privacidad de terceros.';

  @override
  String get disclaimer_modal_privacy_notice_close_button => 'Cerrar';

  @override
  String get disclaimer_modal_privacy_notice_touch_to_view => 'Toca aquí para ver el aviso completo';

  @override
  String get display_options_dialog_title => 'Opciones de Visualización';

  @override
  String get display_options_dialog_number_of_words_to_display => 'Número de palabras a mostrar';

  @override
  String get display_options_dialog_ignored_words => 'Palabras ignoradas';

  @override
  String get display_options_dialog_add_a_word_to_ignore => 'Añadir una palabra a ignorar';

  @override
  String get display_options_dialog_cancel_button => 'Cancelar';

  @override
  String get display_options_dialog_save_button => 'Guardar';

  @override
  String get loading_view_pixel_cat_semantic_label => 'Gato pixelado trabajando';

  @override
  String get chat_date_selector_full_chat => 'Chat Completo';

  @override
  String get chat_message_list_no_messages => 'No hay mensajes en esta fecha.';

  @override
  String activity_heatmap_message_activity(Object year) {
    return 'Actividad de Mensajes ($year)';
  }

  @override
  String get activity_heatmap_no_message_activity => 'No hay actividad de mensajes para este año.';

  @override
  String activity_heatmap_messages_on_date(Object count, Object date) {
    return '$count mensajes en $date.';
  }

  @override
  String get activity_heatmap_close_button => 'Cerrar';

  @override
  String get analysis_result_view_chat_analysis_report_filename => 'reporte_analisis_chat';

  @override
  String get dashboard_view_title => 'Resumen del Grupo';

  @override
  String get frequency_list_view_no_data => 'No se encontraron datos.';

  @override
  String get hourly_activity_chart_title => 'Horas más Activas';

  @override
  String hourly_activity_chart_hour(Object hour) {
    return '${hour}h';
  }

  @override
  String hourly_activity_chart_messages_tooltip(Object count) {
    return '$count mensajes';
  }

  @override
  String participant_stats_view_subtitle(Object messageCount, Object multimediaCount) {
    return '$messageCount mensajes, $multimediaCount archivos multimedia';
  }

  @override
  String get participant_stats_view_most_common_words => 'Palabras más Comunes';

  @override
  String get participant_stats_view_most_common_emojis => 'Emojis más Comunes';

  @override
  String get display_options_dialog_language_selector_title => 'Idioma';

  @override
  String get language_english => 'Inglés';

  @override
  String get language_spanish => 'Español';

  @override
  String get response_time_chart_title => 'Tiempo de Respuesta Habitual';

  @override
  String get response_time_chart_description => 'Mediana: la mitad de las respuestas llega antes. WhatsApp solo guarda los minutos.';

  @override
  String get response_time_chart_under_a_minute => 'menos de 1 min';

  @override
  String conversations_summary(Object count, Object duration) {
    return 'Conversaciones: $count. Se cuenta una nueva tras una pausa de más de $duration (estimado a partir de este chat).';
  }

  @override
  String get sentiment_bar_chart_title => 'Análisis de Sentimiento';

  @override
  String sentiment_bar_chart_positive_tooltip(Object percent) {
    return 'Positivo: $percent%';
  }

  @override
  String sentiment_bar_chart_negative_tooltip(Object percent) {
    return 'Negativo: $percent%';
  }

  @override
  String sentiment_bar_chart_neutral_tooltip(Object percent) {
    return 'Neutral: $percent%';
  }

  @override
  String sentiment_bar_chart_positive_legend(Object count) {
    return '$count positivo';
  }

  @override
  String sentiment_bar_chart_negative_legend(Object count) {
    return '$count negativo';
  }

  @override
  String sentiment_bar_chart_neutral_legend(Object count) {
    return '$count neutral';
  }

  @override
  String sentiment_bar_chart_no_signal_tooltip(Object percent) {
    return 'Sin señal: $percent%';
  }

  @override
  String sentiment_bar_chart_no_signal_legend(Object count) {
    return '$count sin señal';
  }

  @override
  String get sentiment_bar_chart_description => 'Sin señal: mensajes sin palabras ni emojis con carga emocional conocida. El análisis usa un diccionario y no detecta la ironía.';

  @override
  String get writing_style_title => 'Forma de Escribir';

  @override
  String get writing_style_words_per_message => 'Palabras por mensaje';

  @override
  String get writing_style_intensity => 'Intensidad (exclamaciones, emojis, risas, mayúsculas)';

  @override
  String get writing_style_questions => 'Mensajes con preguntas';

  @override
  String get writing_style_ambivalence => 'Mezcla de positivo y negativo';

  @override
  String get writing_style_vocabulary => 'Palabras distintas de cada 50';

  @override
  String sentiment_heatmap_title(Object year) {
    return 'Tendencia de Sentimiento ($year)';
  }

  @override
  String get sentiment_heatmap_no_data => 'No hay datos de sentimiento para este año.';

  @override
  String get sentiment_heatmap_positive => 'Positivo';

  @override
  String get sentiment_heatmap_negative => 'Negativo';

  @override
  String get sentiment_heatmap_neutral => 'Neutral';

  @override
  String sentiment_heatmap_snackbar_content(Object date, Object score, Object sentimentText) {
    return 'Sentimiento $sentimentText ($score) en $date.';
  }

  @override
  String get sentiment_heatmap_close_button => 'Cerrar';

  @override
  String get starters_enders_view_title => 'Iniciadores y Finalizadores de Conversación';

  @override
  String get starters_enders_view_starters_title => 'Iniciadores';

  @override
  String get starters_enders_view_enders_title => 'Finalizadores';

  @override
  String get temporal_analysis_view_title => 'Análisis Temporal';

  @override
  String get threshold_slider_title => 'Umbral de Conversación';

  @override
  String threshold_slider_description(Object duration) {
    return 'Umbral natural detectado: $duration. Usa el deslizador para ajustar.';
  }

  @override
  String get equity_gauges_title => 'Equidad de Participación';

  @override
  String get equity_gauges_messages => 'Mensajes';

  @override
  String get equity_gauges_words => 'Palabras';

  @override
  String get equity_gauges_starts => 'Quién inicia las conversaciones';

  @override
  String get equity_gauges_description => '100 % = todos por igual, 0 % = lo hace todo una sola persona';

  @override
  String get reply_podium_title => '¿A quién le responden más?';

  @override
  String reply_podium_value(Object percent, Object turns) {
    return '$percent% de $turns';
  }

  @override
  String get reply_podium_description => 'Turnos que recibieron respuesta dentro de la misma conversación. Los mensajes seguidos de una persona son un solo turno.';

  @override
  String get interactive_network_graph_title => 'Red de Comunicación';

  @override
  String get network_size_mode_label => 'Tamaño de Avatar:';

  @override
  String get network_size_mode_activity => 'Por Mensajes';

  @override
  String get network_size_mode_uniform => 'Uniforme (20)';

  @override
  String get key_relationships_title => 'Relaciones Clave';

  @override
  String get key_relationships_strong_pair => 'Se responden por igual';

  @override
  String get key_relationships_monologue => 'Casi siempre en un solo sentido';

  @override
  String key_relationships_reciprocity(Object reciprocity) {
    return 'Reciprocidad: $reciprocity';
  }

  @override
  String get top_transitions_view_title => '¿Quién responde a quién?';

  @override
  String top_transitions_view_description(Object maxTransitions, Object topCount) {
    return 'Top $topCount de $maxTransitions transiciones';
  }

  @override
  String top_transitions_view_value(Object count, Object percent) {
    return '$count veces ($percent% de sus respuestas)';
  }

  @override
  String get log_title => 'Registro';

  @override
  String get log_empty => '(vacío)';

  @override
  String get export_button_label => 'Exportar';

  @override
  String get export_csv => 'Exportar como CSV';

  @override
  String get export_json => 'Exportar como JSON';

  @override
  String get export_yaml => 'Exportar como YAML';

  @override
  String get export_toon => 'Exportar como TOON';

  @override
  String get export_image => 'Exportar Imagen';

  @override
  String export_exported_to(Object path) {
    return 'Exportado a: $path';
  }

  @override
  String export_saved_image(Object path) {
    return 'Imagen guardada en: $path';
  }

  @override
  String get export_error_no_directory => 'No se pudo encontrar un directorio adecuado para guardar el archivo.';

  @override
  String export_error_exporting(Object error) {
    return 'Error al exportar: $error';
  }

  @override
  String get export_no_data_provided => 'No se proporcionaron datos estructurados para exportar.';

  @override
  String get open_folder_action => 'Abrir carpeta';

  @override
  String get share_message_analysis => '¡Mira mi análisis de chat!';

  @override
  String share_exported_text(Object file) {
    return 'Exportado $file';
  }

  @override
  String get unsupported_file_title => 'Archivo no soportado';

  @override
  String get unsupported_file_message => 'El archivo seleccionado no es una exportación válida de WhatsApp. Asegúrate de usar una exportación de chat de WhatsApp en el formato correcto.';

  @override
  String get unsupported_file_action => 'OK';

  @override
  String get home_try_sample_chat => 'Probar con un chat de ejemplo';

  @override
  String get log_copy_button => 'Copiar';

  @override
  String get log_copied => 'Registro copiado al portapapeles';

  @override
  String get log_clear_button => 'Limpiar';

  @override
  String get ai_summary_title => 'Resumen para IA';

  @override
  String get ai_summary_description => 'Copia un resumen del análisis y pégalo en tu asistente de IA junto con una de estas preguntas. Incluye los nombres de los participantes, palabras y emojis frecuentes y estadísticas, pero no los mensajes.';

  @override
  String get ai_summary_prompts_title => 'Preguntas sugeridas';

  @override
  String get ai_summary_copy_prompt => 'Copiar pregunta';

  @override
  String get ai_summary_prompt_copied => 'Pregunta copiada';

  @override
  String get ai_summary_copy_button => 'Copiar resumen';

  @override
  String get ai_summary_copied => 'Resumen copiado al portapapeles';

  @override
  String get ai_prompt_summary_title => 'Resumen general';

  @override
  String get ai_prompt_summary_text => 'Con estas estadísticas del chat, resume en 3 o 4 frases qué tan activo es y quiénes participan más.';

  @override
  String get ai_prompt_topics_title => 'Temas';

  @override
  String get ai_prompt_topics_text => 'A partir de las palabras más frecuentes, ¿de qué temas parece tratar este chat?';

  @override
  String get ai_prompt_dynamics_title => 'Dinámica del grupo';

  @override
  String get ai_prompt_dynamics_text => 'Compara a los participantes: ¿quién escribe más, a qué horas y qué palabras o emojis distinguen a cada uno?';
}
