//! Plugins: the extensions Void can run, as cards — the name and a toggle
//! on the first line, the description under them, and the settings button
//! at the foot's end, where the plugin has settings at all. The placeholders
//! are the ones the page is previewed with until plugins land.

use iced::{
    Alignment, Element, Length,
    widget::{Space, column, container, row, text},
};

use crate::settings::{Event, Page, Settings};
use crate::{
    app::Message,
    controls::{Kind, action},
    ctx::Cx,
    fonts::SEMIBOLD,
    form::{self, toggle},
};

/// The event a plugin's card sends.
#[derive(Clone, Debug)]
pub enum PluginsEvent {
    /// The toggle of the plugin by its place.
    Toggle(usize, bool),
    /// The settings button of the plugin by its place.
    Settings(usize),
}

pub(in crate::settings) fn plugins_message(event: PluginsEvent) -> Message {
    crate::app::settings(Event::Plugins(event))
}

/// One plugin as the page shows it: what is on it and how it reads.
/// Enabled and settings are both kept, read by the card.
#[derive(Clone, Debug)]
pub struct Plugin {
    pub name: &'static str,
    pub description: &'static str,
    pub enabled: bool,
    pub has_settings: bool,
}

impl Plugin {
    const fn new(
        name: &'static str,
        description: &'static str,
        enabled: bool,
        has_settings: bool,
    ) -> Self {
        Self {
            name,
            description,
            enabled,
            has_settings,
        }
    }
}

/// The placeholders the page is previewed with.
pub const PLUGINS: [Plugin; 6] = [
    Plugin::new(
        "Message Highlight",
        "Highlights words and phrases in chat, and pings you on what you follow.",
        true,
        true,
    ),
    Plugin::new(
        "Compact Layout",
        "Tightens the room list and the message rows for dense screens.",
        false,
        true,
    ),
    Plugin::new(
        "Status Canvas",
        "Adds a small canvas of animated background to your own avatar.",
        true,
        false,
    ),
    Plugin::new(
        "Sound Pack",
        "Swaps the app's notification sounds for a set of custom ones.",
        false,
        true,
    ),
    Plugin::new(
        "Reading Timer",
        "Times how long you read a channel without acting on it.",
        false,
        false,
    ),
    Plugin::new(
        "Weather Widget",
        "Shows the current temperature under the channel list.",
        false,
        true,
    ),
];

impl Settings {
    pub(in crate::settings) fn plugins_event(
        &mut self,
        event: PluginsEvent,
        cx: &mut Cx<'_>,
    ) {
        match event {
            PluginsEvent::Toggle(index, enabled) => {
                if let Some(plugin) = self.plugins.get_mut(index) {
                    plugin.enabled = enabled;
                    cx.touch();
                }
            }
            PluginsEvent::Settings(_) => {
                // No settings to open yet: the placeholders have none.
            }
        }
    }
}

impl<'a> Page<'a> {
    pub(in crate::settings) fn plugins_page(self) -> Element<'a, Message> {
        let settings = self.s;
        let theme = self.cx.look.theme;
        let head = column![
            form::title(theme, "Plugins"),
            form::note(theme, "Extensions Void runs. The ones here are placeholders for the preview."),
        ]
        .spacing(8);
        let body = iced::widget::responsive(move |size| {
            let _ = size;
            let mut grid = column![].spacing(12);
            for (row_index, pair) in settings.plugins.chunks(2).enumerate() {
                let mut line = row![].spacing(12);
                for (offset, plugin) in pair.iter().enumerate() {
                    let index = row_index * 2 + offset;
                    line = line.push(
                        container(self.plugin_card(index, plugin))
                            .width(Length::FillPortion(1)),
                    );
                }
                if pair.len() == 1 {
                    line = line.push(Space::new().width(Length::FillPortion(1)));
                }
                grid = grid.push(line);
            }
            grid.into()
        });
        column![head, body.height(Length::Shrink)]
            .spacing(16)
            .width(Length::Fill)
            .into()
    }

    fn plugin_card(
        &self,
        index: usize,
        plugin: &'a Plugin,
    ) -> Element<'a, Message> {
        let theme = self.cx.look.theme;
        let head = row![
            text(plugin.name)
                .size(15)
                .font(SEMIBOLD)
                .color(theme.text)
                .width(Length::Fill)
                .wrapping(text::Wrapping::None),
            toggle(
                theme,
                plugin.enabled,
                Some(plugins_message(PluginsEvent::Toggle(index, !plugin.enabled))),
            ),
        ]
        .spacing(12)
        .align_y(Alignment::Center)
        .width(Length::Fill);
        let description = text(plugin.description)
            .size(13)
            .color(theme.secondary)
            .width(Length::Fill);
        let mut body = column![head, description].spacing(10).width(Length::Fill);
        if plugin.has_settings {
            body = body
                .push(Space::new().height(Length::Fill))
                .push(
                    row![
                        Space::new().width(Length::Fill),
                        action(
                            theme,
                            "Settings",
                            Kind::Plain,
                            Some(plugins_message(PluginsEvent::Settings(index))),
                        )
                        .small(),
                    ]
                    .width(Length::Fill),
                );
        }
        // One card's face: the sidebar's paint, ringed like a marketplace card.
        let ground = theme.sidebar;
        let line = theme.line;
        container(body)
            .padding(16)
            .width(Length::Fill)
            .height(Length::Fixed(156.0))
            .style(move |_| {
                container::Style {
                    background: Some(ground.into()),
                    border: iced::Border {
                        color: line,
                        width: 1.0,
                        radius: 8.0.into(),
                    },
                    ..Default::default()
                }
            })
            .into()
    }
}
