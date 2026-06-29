import Component from "@glimmer/component";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { settings, themePrefix } from "virtual:theme";
import DButton from "discourse/ui-kit/d-button";
import { i18n } from "discourse-i18n";

const EMAIL_PATTERN = /^[^\s@?#&]+@[^\s@?#&]+$/;

export default class AnonymousEmailContact extends Component {
  @service currentUser;

  get contact() {
    if (this.currentUser) {
      return null;
    }

    const username = this.args.user?.username;
    if (!username) {
      return null;
    }

    const contacts = settings.contacts ?? [];
    return (
      contacts.find(
        (entry) =>
          entry.username?.toLowerCase() === username.toLowerCase() &&
          EMAIL_PATTERN.test(entry.email?.trim() ?? "")
      ) ?? null
    );
  }

  get mailto() {
    if (!this.contact) {
      return null;
    }
    return `mailto:${this.contact.email.trim()}`;
  }

  @action
  sendEmail() {
    window.location.href = this.mailto;
  }

  <template>
    {{#if this.contact}}
      <li class="anonymous-email-contact__item">
        <DButton
          @action={{this.sendEmail}}
          @icon="envelope"
          @translatedLabel={{i18n (themePrefix "email_button_label")}}
          class="btn-primary anonymous-email-contact__button"
          data-mailto={{this.mailto}}
        />
      </li>
    {{/if}}
  </template>
}
