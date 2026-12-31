import ChatAnalyzer
-- `lake env lean ChatAnalyzer/Audit.lean`: axiomas usados (no debe salir `sorryAx`).
#print axioms Equity.pairSum_le
#print axioms Equity.old_gini_le
#print axioms Equity.pairSum_eq_zero
#print axioms Flow.speaking_eq_listening
#print axioms Flow.two_person_reciprocity_chat
#print axioms Influence.stationary_is_activity
#print axioms Conversations.segment_gaps
#print axioms Conversations.segment_length
#print axioms Conversations.percentile_is_circular
#print axioms Conversations.median_le
#print axioms Order.minute_sort_loses_order
#print axioms Order.order_recovered
#print axioms Messages.valence_mono
#print axioms Messages.calm_bounds
#print axioms Messages.absent_le_one
#print axioms Parser.parse_lossless
#print axioms Parser.parse_render
#print axioms Parser.format_is_ambiguous
#print axioms Parser.parse_split
#print axioms Parser.splitAuthor_correct
#print axioms Parser.to24_correct
