@{
    EntryPoints = @(
        'bar_replay_coach.lua'
    )
    # These files are not installed. Updates remove them from older Opening Coach installations.
    LegacyEntryPoints = @(
        'bar_learning_coach.lua'
        'bar_learning_coach_debug.lua'
    )
    Helpers = @(
        'energy_stall.lua'
        'episode_aggregator.lua'
        'history_buffer.lua'
        'issue_ranker.lua'
        'replay_context.lua'
        'replay_observation.lua'
        'replay_collector.lua'
        'replay_report.lua'
        'replay_report_presentation.lua'
        'replay_session.lua'
        'training_task_selector.lua'
    )
    LegacyHelperDirectory = 'bar_learning_coach'
    # These files are not installed. They remain listed only for safe cleanup during update or uninstall.
    LegacyHelpers = @(
        'coach_presentation.lua'
        'energy_stall.lua'
        'energy_stall_recommendation.lua'
        'episode_aggregator.lua'
        'history_buffer.lua'
        'issue_ranker.lua'
        'opening_adapter.lua'
        'opening_context.lua'
        'opening_progress.lua'
        'opening_tracker.lua'
        'replay_context.lua'
        'replay_observation.lua'
        'replay_opening_collector.lua'
        'replay_report.lua'
        'replay_report_presentation.lua'
        'replay_session.lua'
        'snapshot_collector.lua'
        'training_task_selector.lua'
    )
}
