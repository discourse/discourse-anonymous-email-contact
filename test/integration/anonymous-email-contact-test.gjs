import { render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { settings } from "virtual:theme";
import PluginOutlet from "discourse/components/plugin-outlet";
import lazyHash from "discourse/helpers/lazy-hash";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import AnonymousEmailContact from "../../discourse/components/anonymous-email-contact";

const CONTACT = { username: "press_team", email: "press@example.com" };

module(
  "Integration | Component | anonymous-email-contact (anonymous visitor)",
  function (hooks) {
    setupRenderingTest(hooks, { anonymous: true });

    hooks.afterEach(function () {
      settings.contacts = [];
    });

    test("renders an Email button (DButton) for a configured contact", async function (assert) {
      settings.contacts = [CONTACT];
      this.user = { username: "press_team" };

      await render(
        <template><AnonymousEmailContact @user={{this.user}} /></template>
      );

      assert
        .dom(
          "li.anonymous-email-contact__item button.anonymous-email-contact__button"
        )
        .exists("renders a <button>, wrapped in its own <li>");
      assert
        .dom("button.anonymous-email-contact__button")
        .hasAttribute("data-mailto", "mailto:press@example.com");
      assert
        .dom("button.anonymous-email-contact__button.btn-primary")
        .exists("matches the core Message button's btn-primary style");
      assert
        .dom("button.anonymous-email-contact__button .d-icon-envelope")
        .exists("uses the envelope icon, matching the core Message button");
      assert
        .dom("button.anonymous-email-contact__button .d-button-label")
        .exists("renders the translated label");
    });

    test("matches the configured username case-insensitively", async function (assert) {
      settings.contacts = [
        { username: "Press_Team", email: "press@example.com" },
      ];
      this.user = { username: "press_team" };

      await render(
        <template><AnonymousEmailContact @user={{this.user}} /></template>
      );

      assert.dom(".anonymous-email-contact__button").exists();
    });

    test("renders nothing for a user not in the contacts list", async function (assert) {
      settings.contacts = [CONTACT];
      this.user = { username: "someone_else" };

      await render(
        <template><AnonymousEmailContact @user={{this.user}} /></template>
      );

      assert.dom(".anonymous-email-contact__button").doesNotExist();
      assert
        .dom("li.anonymous-email-contact__item")
        .doesNotExist("no empty <li> is left in the controls list");
    });

    test("renders nothing when the matched contact has a blank email", async function (assert) {
      settings.contacts = [{ username: "press_team", email: "   " }];
      this.user = { username: "press_team" };

      await render(
        <template><AnonymousEmailContact @user={{this.user}} /></template>
      );

      assert.dom(".anonymous-email-contact__button").doesNotExist();
    });

    test("renders nothing when the matched contact's email is malformed", async function (assert) {
      settings.contacts = [{ username: "press_team", email: "not-an-email" }];
      this.user = { username: "press_team" };

      await render(
        <template><AnonymousEmailContact @user={{this.user}} /></template>
      );

      assert
        .dom(".anonymous-email-contact__button")
        .doesNotExist("a value without a clean local@domain shape is rejected");
    });

    test("renders nothing when no contacts are configured", async function (assert) {
      settings.contacts = [];
      this.user = { username: "press_team" };

      await render(
        <template><AnonymousEmailContact @user={{this.user}} /></template>
      );

      assert.dom(".anonymous-email-contact__button").doesNotExist();
    });

    test("wires into the user-card outlet via outletArgs.user", async function (assert) {
      settings.contacts = [CONTACT];
      this.user = { username: "press_team" };

      await render(
        <template>
          <PluginOutlet
            @name="user-card-below-message-button"
            @outletArgs={{lazyHash user=this.user}}
          />
        </template>
      );

      assert
        .dom("button.anonymous-email-contact__button")
        .hasAttribute("data-mailto", "mailto:press@example.com");
    });

    test("wires into the user-profile outlet via outletArgs.model", async function (assert) {
      settings.contacts = [CONTACT];
      this.user = { username: "press_team" };

      await render(
        <template>
          <PluginOutlet
            @name="user-profile-controls"
            @outletArgs={{lazyHash model=this.user}}
          />
        </template>
      );

      assert
        .dom("button.anonymous-email-contact__button")
        .hasAttribute("data-mailto", "mailto:press@example.com");
    });
  }
);

module(
  "Integration | Component | anonymous-email-contact (logged-in viewer)",
  function (hooks) {
    setupRenderingTest(hooks);

    hooks.afterEach(function () {
      settings.contacts = [];
    });

    test("never renders for a logged-in viewer, even if configured", async function (assert) {
      settings.contacts = [CONTACT];
      this.user = { username: "press_team" };

      await render(
        <template><AnonymousEmailContact @user={{this.user}} /></template>
      );

      assert
        .dom(".anonymous-email-contact__button")
        .doesNotExist("logged-in users keep core's private message button");
    });
  }
);
